<?php

namespace Tests\Feature;

use App\Jobs\SendRecoveryInstructions;
use App\Models\Job;
use App\Models\Portfolio;
use App\Models\User;
use App\Notifications\RecoveryToken;
use App\Services\SyncService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Notification;
use Illuminate\Support\Facades\Password;
use Illuminate\Support\Facades\Queue;
use Illuminate\Support\Str;
use Tests\TestCase;

class SecurityTest extends TestCase
{
    use RefreshDatabase;

    private function user(array $extra = []): User
    {
        return User::factory()->create(array_merge(['is_active' => true, 'role' => 'user'], $extra))->refresh();
    }

    private function portfolio(User $user): Portfolio
    {
        return Portfolio::create(['user_id' => $user->id, 'title' => 'Private', 'slug' => Str::uuid(), 'status' => 'pending']);
    }

    public function test_anonymous_and_cross_account_requests_are_denied(): void
    {
        $a = $this->user();
        $b = $this->user();
        $p = $this->portfolio($b);
        $this->getJson('/api/v1/portfolios')->assertUnauthorized();
        $this->actingAs($a, 'sanctum');
        $this->getJson("/api/v1/portfolios/$p->id")->assertForbidden();
        $this->putJson("/api/v1/portfolios/$p->id", ['title' => 'Stolen', 'revision' => 1])->assertForbidden();
        $this->deleteJson("/api/v1/portfolios/$p->id", ['revision' => 1])->assertForbidden();
        $this->getJson("/api/v1/portfolios/$p->id/projects")->assertForbidden();
        $p->delete();
        $this->postJson("/api/v1/portfolios/$p->id/restore", ['revision' => 1])->assertForbidden();
        $this->getJson('/api/v1/sync')->assertOk()->assertJsonCount(0, 'data');
    }

    public function test_token_login_logout_and_suspension(): void
    {
        $u = $this->user(['password' => Hash::make('Correct123!')]);
        $this->postJson('/api/v1/auth/login', ['email' => $u->email, 'password' => 'Wrong123!'])->assertUnauthorized();
        $token = $this->postJson('/api/v1/auth/login', ['email' => $u->email, 'password' => 'Correct123!'])->assertOk()->json('token');
        $this->withToken($token)->getJson('/api/v1/users/me')->assertOk();
        $u->update(['is_active' => false]);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/users/me')->assertForbidden();
        $u->update(['is_active' => true]);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson('/api/v1/auth/logout')->assertNoContent();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/users/me')->assertUnauthorized();
    }

    public function test_registration_cannot_assign_admin_role(): void
    {
        $this->postJson('/api/v1/auth/register', ['name' => 'New', 'email' => 'new@example.com', 'password' => 'Secure123!', 'password_confirmation' => 'Secure123!', 'role' => 'admin'])->assertCreated()->assertJsonPath('user.role', 'user');
    }

    public function test_password_recovery_requires_single_use_unexpired_token(): void
    {
        Notification::fake();
        Queue::fake();
        $u = $this->user();
        $this->postJson('/api/v1/auth/forgot-password', ['email' => $u->email])->assertOk();
        Queue::assertPushed(SendRecoveryInstructions::class);
        (new SendRecoveryInstructions($u->email))->handle();
        Notification::assertSentTo($u, RecoveryToken::class);
        $token = Password::createToken($u);
        $data = ['email' => $u->email, 'password' => 'NewPassword123!', 'password_confirmation' => 'NewPassword123!'];
        $this->postJson('/api/v1/auth/reset-password', $data)->assertUnprocessable();
        $this->postJson('/api/v1/auth/reset-password', $data + ['token' => $token])->assertOk();
        $this->travel(61)->seconds();
        $this->postJson('/api/v1/auth/reset-password', $data + ['token' => $token])->assertUnprocessable();
        $token = Password::createToken($u);
        DB::table('password_reset_tokens')->update(['created_at' => now()->subHours(2)]);
        $this->travel(61)->seconds();
        $this->postJson('/api/v1/auth/reset-password', $data + ['token' => $token])->assertUnprocessable();
    }

    public function test_password_change_verifies_current_password_and_revokes_tokens(): void
    {
        $u = $this->user(['password' => Hash::make('OldPassword123!')]);
        $u->createToken('test');
        $this->actingAs($u, 'sanctum');
        $data = ['password' => 'NewPassword123!', 'password_confirmation' => 'NewPassword123!'];
        $this->postJson('/api/v1/auth/password', $data + ['current_password' => 'Wrong123!'])->assertUnprocessable();
        $this->postJson('/api/v1/auth/password', $data + ['current_password' => 'OldPassword123!'])->assertOk();
        $this->assertTrue(Hash::check('NewPassword123!', $u->fresh()->password));
        $this->assertCount(0, $u->tokens()->get());
    }

    public function test_slug_updates_and_moderation(): void
    {
        $u = $this->user();
        $p = $this->portfolio($u);
        $this->actingAs($u, 'sanctum');
        $this->putJson("/api/v1/portfolios/$p->id", ['slug' => $p->slug, 'revision' => 1])->assertOk();
        $q = $this->portfolio($u);
        $this->putJson("/api/v1/portfolios/$p->id", ['slug' => $q->slug, 'revision' => 2])->assertUnprocessable();
        $this->putJson("/api/v1/portfolios/$p->id", ['status' => 'pending', 'revision' => 2])->assertOk();
        $admin = $this->user(['role' => 'admin']);
        $this->actingAs($admin, 'web')->withSession(['auth_version' => $admin->auth_version]);
        $this->post("/admin/portfolios/$p->id/reject", ['reason' => 'Needs details'])->assertRedirect();
        $this->assertDatabaseHas('portfolios', ['id' => $p->id, 'status' => 'rejected', 'rejection_reason' => 'Needs details', 'reviewer_id' => $admin->id]);
        $this->post("/admin/portfolios/$p->id/approve")->assertUnprocessable();
        $this->actingAs($u, 'web');
        $this->post("/admin/portfolios/$q->id/approve")->assertRedirect('/admin/login');
    }

    public function test_sync_idempotency_conflicts_and_deletion_cursors(): void
    {
        $u = $this->user();
        $s = app(SyncService::class);
        $op = ['operation_id' => Str::uuid()->toString(), 'entity' => 'portfolio', 'action' => 'create', 'payload' => ['title' => 'Offline', 'slug' => 'offline']];
        $p = $s->apply($u, $op);
        $this->assertEquals($p, $s->apply($u, $op));
        $this->assertDatabaseCount('portfolios', 1);
        $project = $s->apply($u, ['operation_id' => Str::uuid()->toString(), 'entity' => 'project', 'action' => 'create', 'payload' => ['portfolio_id' => $p['id'], 'content' => ['title' => 'Project']]]);
        $this->actingAs($u, 'sanctum');
        $this->postJson('/api/v1/sync', ['operation_id' => Str::uuid(), 'entity' => 'portfolio', 'action' => 'update', 'entity_id' => $p['id'], 'revision' => 99, 'payload' => ['title' => 'Conflict']])->assertConflict();
        $cursor = 0;
        $events = [];
        do {
            $page = $s->pull($u, $cursor, 1);
            $events = array_merge($events, $page['data']->all());
            $cursor = $page['cursor'];
        } while ($page['has_more']);
        $this->assertCount(2, $events);
        $s->apply($u, ['operation_id' => Str::uuid()->toString(), 'entity' => 'portfolio', 'action' => 'delete', 'entity_id' => $p['id'], 'revision' => 1]);
        $page = $s->pull($u, $cursor, 50);
        $this->assertCount(1, $page['data']);
        $this->assertNotNull($page['data'][0]['payload']['deleted_at']);
        $this->assertCount(0, $s->pull($u, $page['cursor'], 50)['data']);
    }

    public function test_authentication_is_rate_limited(): void
    {
        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/v1/auth/login', ['email' => 'nobody@example.com', 'password' => 'Wrong123!'])->assertUnauthorized();
        }
        $this->postJson('/api/v1/auth/login', ['email' => 'nobody@example.com', 'password' => 'Wrong123!'])->assertStatus(429);
    }

    public function test_nested_projects_cannot_be_reparented_or_read_by_other_accounts(): void
    {
        $owner = $this->user();
        $other = $this->user();
        $p = $this->portfolio($owner);
        $foreign = $this->portfolio($other);
        $project = app(SyncService::class)->apply($owner, ['operation_id' => Str::uuid()->toString(), 'entity' => 'project', 'action' => 'create', 'payload' => ['portfolio_id' => $p->id, 'content' => ['title' => 'Private project']]]);
        $this->actingAs($other, 'sanctum');
        $this->getJson("/api/v1/portfolios/$p->id/projects/{$project['id']}")->assertForbidden();
        $this->postJson('/api/v1/sync', ['operation_id' => Str::uuid(), 'entity' => 'project', 'action' => 'update', 'entity_id' => $project['id'], 'revision' => 1, 'payload' => ['portfolio_id' => $foreign->id, 'content' => ['title' => 'Stolen']]])->assertNotFound();
    }

    public function test_owners_cannot_assign_moderation_or_ownership_fields(): void
    {
        $u = $this->user();
        $other = $this->user();
        $this->actingAs($u, 'sanctum');
        $response = $this->postJson('/api/v1/portfolios', ['title' => 'Owned', 'slug' => 'owned', 'status' => 'draft', 'user_id' => $other->id, 'reviewer_id' => $other->id]);
        $response->assertCreated()->assertJsonPath('data.user_id', $u->id)->assertJsonPath('data.reviewer_id', null);
        $this->postJson('/api/v1/sync', ['operation_id' => Str::uuid(), 'entity' => 'portfolio', 'action' => 'update', 'entity_id' => $response->json('data.id'), 'revision' => 1, 'payload' => ['status' => 'approved']])->assertUnprocessable();
    }

    public function test_progress_is_staff_only_and_contains_aggregate_data(): void
    {
        $u = $this->user();
        $this->actingAs($u, 'sanctum');
        $this->getJson('/api/v1/academic/progress')->assertForbidden();
        foreach (['admin', 'teacher', 'coordinator'] as $role) {
            $staff = $this->user(['role' => $role]);
            $this->actingAs($staff, 'sanctum');
            $this->getJson('/api/v1/academic/progress')->assertOk()->assertJsonPath('data.0.id', $u->id)->assertJsonMissingPath('data.0.password');
        }
    }

    public function test_job_applications_are_real_idempotent_and_owned(): void
    {
        $u = $this->user();
        $other = $this->user();
        $job = Job::create(['title' => 'Developer', 'company' => 'Company', 'location' => 'Remote', 'description' => 'Develop applications', 'status' => 'active']);
        $this->actingAs($u, 'sanctum');
        $this->getJson('/api/v1/jobs')->assertOk()->assertJsonPath('data.0.id', $job->id);
        $this->postJson("/api/v1/jobs/$job->id/apply", ['user_id' => $other->id])->assertCreated()->assertJsonPath('data.user_id', $u->id);
        $this->postJson("/api/v1/jobs/$job->id/apply")->assertOk();
        $this->assertDatabaseCount('applications', 1);
        $this->actingAs($other, 'sanctum');
        $this->getJson('/api/v1/applications')->assertJsonCount(0, 'data.data');
        $job->update(['status' => 'inactive']);
        $this->postJson("/api/v1/jobs/$job->id/apply")->assertUnprocessable();
    }

    public function test_password_change_invalidates_existing_admin_sessions(): void
    {
        $admin = $this->user(['role' => 'admin', 'password' => Hash::make('OldPassword123!')]);
        $this->actingAs($admin, 'sanctum')->postJson('/api/v1/auth/password', ['current_password' => 'OldPassword123!', 'password' => 'NewPassword123!', 'password_confirmation' => 'NewPassword123!'])->assertOk();
        $this->assertSame(2, $admin->fresh()->auth_version);
        $this->actingAs($admin->fresh(), 'web')->withSession(['auth_version' => 1])->get('/admin/dashboard')->assertRedirect('/admin/login');
    }

    public function test_sync_limits_and_duplicate_slugs_do_not_create_partial_events(): void
    {
        $u = $this->user();
        $this->portfolio($u);
        $this->actingAs($u, 'sanctum');
        $this->getJson('/api/v1/sync?limit=0')->assertUnprocessable();
        $this->getJson('/api/v1/sync?limit=100000')->assertUnprocessable();
        $slug = Portfolio::first()->slug;
        $this->postJson('/api/v1/sync', ['operation_id' => Str::uuid(), 'entity' => 'portfolio', 'action' => 'create', 'payload' => ['title' => 'Duplicate', 'slug' => $slug]])->assertUnprocessable();
        $this->assertDatabaseCount('portfolios', 1);
        $this->assertDatabaseCount('sync_receipts', 0);
    }

    public function test_legacy_bcrypt_is_upgraded_only_after_verified_login(): void
    {
        $u = $this->user();
        DB::table('users')->where('id', $u->id)->update(['password' => password_hash('OldPassword123!', PASSWORD_BCRYPT)]);
        $u->refresh();
        $old = $u->password;
        $this->postJson('/api/v1/auth/login', ['email' => $u->email, 'password' => 'Wrong123!'])->assertUnauthorized();
        $this->assertSame($old, $u->fresh()->password);
        $this->postJson('/api/v1/auth/login', ['email' => $u->email, 'password' => 'OldPassword123!'])->assertOk();
        $this->assertStringStartsWith('$argon2id$', $u->fresh()->password);
    }

    public function test_editing_approved_project_invalidates_approval_atomically(): void
    {
        $u = $this->user();
        $p = $this->portfolio($u);
        $p->update(['status' => 'approved', 'reviewed_at' => now()]);
        $data = app(SyncService::class)->apply($u, ['operation_id' => Str::uuid()->toString(), 'entity' => 'project', 'action' => 'create', 'payload' => ['portfolio_id' => $p->id, 'content' => ['title' => 'New project']]]);
        $this->assertSame('draft', $p->fresh()->status);
        $this->assertNull($p->fresh()->reviewed_at);
        $this->assertSame(2, $data['_portfolio_revision']);
    }

    public function test_recovery_responses_do_not_reveal_account_existence(): void
    {
        Queue::fake();
        $u = $this->user();
        $known = $this->postJson('/api/v1/auth/forgot-password', ['email' => $u->email])->assertOk()->json();
        $unknown = $this->postJson('/api/v1/auth/forgot-password', ['email' => 'unknown@example.com'])->assertOk()->json();
        $this->assertSame($known, $unknown);
        Queue::assertPushed(SendRecoveryInstructions::class, 2);
    }

    public function test_resume_profile_rejects_credentials_and_privileged_fields(): void
    {
        $u = $this->user();
        $this->actingAs($u, 'sanctum');
        $this->postJson('/api/v1/sync', ['operation_id' => Str::uuid(), 'entity' => 'resume', 'action' => 'create', 'payload' => ['content' => ['profile' => ['role' => 'admin', 'password' => 'do-not-store']]]])->assertUnprocessable();
        $this->assertDatabaseCount('account_documents', 0);
        $this->assertDatabaseCount('sync_receipts', 0);
    }
}
