<?php

namespace Tests\Feature;

use App\Enums\RoleName;
use App\Models\Role;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class UserManagementTest extends TestCase
{
    public function test_last_admin_cannot_demote_themselves(): void
    {
        $admin = $this->user(RoleName::Admin);

        $this->actingAs($admin)->putJson('/api/users/'.$admin->id, ['role' => 'viewer'])
            ->assertStatus(422)
            ->assertJsonPath('success', false)
            ->assertJsonPath('code', 'LAST_ADMIN');

        $this->assertTrue($admin->fresh()->isAdmin());
    }

    /**
     * The policy refuses self-deletion, so the only admin cannot remove itself
     * even before the LAST_ADMIN guard is reached. Both layers matter: the
     * policy protects every user, the guard protects the role.
     */
    public function test_admin_cannot_delete_their_own_account(): void
    {
        $admin = $this->user(RoleName::Admin);

        $this->actingAs($admin)->deleteJson('/api/users/'.$admin->id)
            ->assertForbidden();

        $this->assertDatabaseHas('users', ['id' => $admin->id]);
    }

    public function test_second_admin_may_be_demoted(): void
    {
        $first = $this->user(RoleName::Admin);
        $second = $this->user(RoleName::Admin);

        $this->actingAs($first)->putJson('/api/users/'.$second->id, ['role' => 'developer'])
            ->assertOk();

        $this->assertFalse($second->fresh()->isAdmin());
    }

    public function test_admin_may_be_removed_when_another_remains(): void
    {
        $first = $this->user(RoleName::Admin);
        $second = $this->user(RoleName::Admin);

        $this->actingAs($first)->deleteJson('/api/users/'.$second->id)->assertOk();

        // Users are soft-deleted so the audit trail keeps pointing at a real row.
        $this->assertSoftDeleted('users', ['id' => $second->id]);
    }

    public function test_unknown_role_is_rejected_instead_of_violating_not_null(): void
    {
        $admin = $this->user(RoleName::Admin);
        $target = $this->user(RoleName::Developer);

        $this->actingAs($admin)->putJson('/api/users/'.$target->id, ['role' => 'owner'])
            ->assertStatus(422);

        $this->assertSame(RoleName::Developer, $target->fresh()->role->name);
    }

    public function test_role_is_not_a_writable_mass_assignment_target(): void
    {
        $admin = $this->user(RoleName::Admin);
        $developerRoleId = Role::query()->where('name', RoleName::Developer)->value('id');

        $response = $this->actingAs($admin)->putJson('/api/users/'.$admin->id, [
            'name' => 'Renamed Admin',
            'role_id' => $developerRoleId,
        ])->assertOk();

        $this->assertSame('Renamed Admin', $admin->fresh()->name);
        $this->assertSame(RoleName::Admin, $admin->fresh()->role->name);
        $this->assertStringNotContainsString('role_id', json_encode($response->json()));
    }

    /**
     * `min:12` on its own accepts "aaaaaaaaaaaa", which is why the composition
     * rules are enforced on every path that sets a password.
     */
    public function test_user_creation_rejects_a_long_but_weak_password(): void
    {
        $admin = $this->user(RoleName::Admin);

        $this->actingAs($admin)->postJson('/api/users', [
            'name' => 'Weak',
            'email' => 'weak@test.local',
            'password' => 'aaaaaaaaaaaa',
            'role' => RoleName::Viewer->value,
        ])->assertStatus(422);

        $this->assertSame(0, User::query()->where('email', 'weak@test.local')->count());
    }

    public function test_user_creation_accepts_a_strong_password(): void
    {
        $admin = $this->user(RoleName::Admin);

        $this->actingAs($admin)->postJson('/api/users', [
            'name' => 'Strong',
            'email' => 'strong@test.local',
            'password' => 'Str0ng!Passw0rd#1',
            'role' => RoleName::Viewer->value,
        ])->assertStatus(201);

        $this->assertTrue(Hash::check('Str0ng!Passw0rd#1', User::query()->where('email', 'strong@test.local')->value('password')));
    }

    public function test_password_reset_rejects_a_long_but_weak_password(): void
    {
        $admin = $this->user(RoleName::Admin);
        $target = $this->user(RoleName::Developer);

        $this->actingAs($admin)->putJson('/api/users/'.$target->id, ['password' => 'aaaaaaaaaaaa'])
            ->assertStatus(422);

        $this->assertTrue(Hash::check('passwordpassword', $target->fresh()->password));
    }
}
