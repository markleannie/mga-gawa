<?php

namespace Tests\Feature;

use App\Enums\RoleName;
use App\Models\AuditLog;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class ProfileTest extends TestCase
{
    private const CURRENT = 'passwordpassword';

    private const NEW = 'N3w!Passw0rd#2026';

    public function test_a_user_can_change_their_own_password(): void
    {
        $user = $this->user(RoleName::Developer);

        $this->actingAs($user)->putJson('/api/profile/password', [
            'current_password' => self::CURRENT,
            'password' => self::NEW,
            'password_confirmation' => self::NEW,
        ])->assertOk()->assertJsonPath('success', true);

        $this->assertTrue(Hash::check(self::NEW, $user->fresh()->password));
    }

    public function test_profile_returns_the_current_user(): void
    {
        $user = $this->user(RoleName::Developer);

        $this->actingAs($user)->getJson('/api/profile')
            ->assertOk()
            ->assertJsonPath('data.email', $user->email)
            ->assertJsonPath('data.role', RoleName::Developer->value);
    }

    /**
     * The whole point of requiring the current password: without it, anyone who
     * steals a live session can change the password and lock the owner out.
     */
    public function test_the_current_password_must_be_correct(): void
    {
        $user = $this->user(RoleName::Developer);

        $this->actingAs($user)->putJson('/api/profile/password', [
            'current_password' => 'not-my-password',
            'password' => self::NEW,
            'password_confirmation' => self::NEW,
        ])->assertStatus(422)
            ->assertJsonValidationErrors('current_password');

        $this->assertTrue(Hash::check(self::CURRENT, $user->fresh()->password));
    }

    public function test_the_policy_applies_to_self_service_changes(): void
    {
        $user = $this->user(RoleName::Viewer);

        $this->actingAs($user)->putJson('/api/profile/password', [
            'current_password' => self::CURRENT,
            'password' => 'aaaaaaaaaaaa',
            'password_confirmation' => 'aaaaaaaaaaaa',
        ])->assertStatus(422)->assertJsonValidationErrors('password');

        $this->assertTrue(Hash::check(self::CURRENT, $user->fresh()->password));
    }

    public function test_the_confirmation_must_match(): void
    {
        $user = $this->user(RoleName::Viewer);

        $this->actingAs($user)->putJson('/api/profile/password', [
            'current_password' => self::CURRENT,
            'password' => self::NEW,
            'password_confirmation' => 'Different!Passw0rd#2',
        ])->assertStatus(422)->assertJsonValidationErrors('password');

        $this->assertTrue(Hash::check(self::CURRENT, $user->fresh()->password));
    }

    /**
     * Reusing the old password is the one case a self-service change must
     * refuse: it is indistinguishable from no change at all.
     */
    public function test_the_new_password_must_differ_from_the_current_one(): void
    {
        $user = $this->user(RoleName::Viewer);

        $this->actingAs($user)->putJson('/api/profile/password', [
            'current_password' => self::CURRENT,
            'password' => self::CURRENT,
            'password_confirmation' => self::CURRENT,
        ])->assertStatus(422);

        $this->assertTrue(Hash::check(self::CURRENT, $user->fresh()->password));
    }

    /**
     * The change must not be usable to grant oneself a role. /profile never
     * accepts one, and /users stays admin-only, so there is no path to
     * self-promotion from a non-admin account.
     */
    public function test_a_non_admin_cannot_escalate_through_the_profile_endpoint(): void
    {
        $viewer = $this->user(RoleName::Viewer);

        $this->actingAs($viewer)->putJson('/api/profile/password', [
            'current_password' => self::CURRENT,
            'password' => self::NEW,
            'password_confirmation' => self::NEW,
            'role' => RoleName::Admin->value,
        ])->assertOk();

        $this->assertFalse($viewer->fresh()->isAdmin());
    }

    public function test_a_non_admin_still_cannot_edit_another_user(): void
    {
        $viewer = $this->user(RoleName::Viewer);
        $victim = $this->user(RoleName::Viewer);

        $this->actingAs($viewer)->putJson('/api/users/'.$victim->id, [
            'password' => self::NEW,
        ])->assertForbidden();
    }

    public function test_guests_cannot_reach_the_profile_endpoints(): void
    {
        $this->putJson('/api/profile/password', [
            'current_password' => self::CURRENT,
            'password' => self::NEW,
            'password_confirmation' => self::NEW,
        ])->assertUnauthorized();

        $this->getJson('/api/profile')->assertUnauthorized();
    }

    public function test_the_change_is_audited(): void
    {
        $user = $this->user(RoleName::Developer);

        $this->actingAs($user)->putJson('/api/profile/password', [
            'current_password' => self::CURRENT,
            'password' => self::NEW,
            'password_confirmation' => self::NEW,
        ])->assertOk();

        $this->assertDatabaseHas('audit_logs', [
            'action' => 'user.password_changed',
            'user_id' => $user->id,
            'resource_type' => User::class,
            'resource_id' => $user->id,
        ]);

        $entry = AuditLog::query()->where('action', 'user.password_changed')->latest('id')->first();
        $this->assertNotNull($entry);
        $this->assertStringNotContainsString(self::NEW, (string) json_encode($entry->metadata));
        $this->assertStringNotContainsString(self::CURRENT, (string) json_encode($entry->metadata));
    }
}
