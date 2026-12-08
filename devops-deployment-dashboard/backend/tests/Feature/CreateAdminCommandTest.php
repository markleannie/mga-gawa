<?php

namespace Tests\Feature;

use App\Enums\RoleName;
use App\Models\Role;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Laravel\Fortify\Actions\EnableTwoFactorAuthentication;
use Tests\TestCase;

/**
 * The dashboard has no self-service signup by design, so this command is the
 * only way to obtain the first administrator. That makes it a security boundary
 * as much as a convenience.
 */
class CreateAdminCommandTest extends TestCase
{
    public function test_it_creates_an_administrator(): void
    {
        $this->artisan('app:create-admin', [
            '--name' => 'Ops',
            '--email' => 'ops@test.local',
            '--password' => 'Str0ng!Passw0rd#1',
        ])->assertExitCode(0);

        $user = User::query()->where('email', 'ops@test.local')->firstOrFail();
        $this->assertTrue($user->isAdmin());
        $this->assertNotSame('Str0ng!Passw0rd#1', $user->password);
        $this->assertTrue(Hash::check('Str0ng!Passw0rd#1', $user->password));
    }

    public function test_it_honours_the_requested_role(): void
    {
        $this->artisan('app:create-admin', [
            '--name' => 'Dev',
            '--email' => 'dev@test.local',
            '--password' => 'Str0ng!Passw0rd#1',
            '--role' => RoleName::Developer->value,
        ])->assertExitCode(0);

        $this->assertTrue(User::query()->where('email', 'dev@test.local')->firstOrFail()->isDeveloper());
    }

    public function test_it_seeds_roles_when_the_table_is_empty(): void
    {
        // Mirrors a database restored from a dump, where the entrypoint that
        // normally seeds roles never ran.
        Role::query()->delete();

        $this->artisan('app:create-admin', [
            '--name' => 'Ops',
            '--email' => 'ops@test.local',
            '--password' => 'Str0ng!Passw0rd#1',
        ])->assertExitCode(0);

        $this->assertTrue(User::query()->where('email', 'ops@test.local')->firstOrFail()->isAdmin());
    }

    public function test_it_rejects_a_password_that_is_long_but_weak(): void
    {
        $this->artisan('app:create-admin', [
            '--name' => 'Ops',
            '--email' => 'ops@test.local',
            '--password' => 'aaaaaaaaaaaa',
        ])->assertExitCode(1);

        $this->assertSame(0, User::query()->where('email', 'ops@test.local')->count());
    }

    public function test_it_refuses_to_overwrite_an_existing_account(): void
    {
        $existing = $this->user(RoleName::Admin);

        $this->artisan('app:create-admin', [
            '--name' => 'Someone',
            '--email' => $existing->email,
            '--password' => 'An0ther!Passw0rd#2',
        ])->assertExitCode(1);

        $this->assertTrue(Hash::check('passwordpassword', $existing->fresh()->password));
    }

    public function test_force_recovers_access_to_an_existing_account(): void
    {
        $existing = $this->user(RoleName::Admin);

        $this->artisan('app:create-admin', [
            '--name' => $existing->name,
            '--email' => $existing->email,
            '--password' => 'An0ther!Passw0rd#2',
            '--force' => true,
        ])->assertExitCode(0);

        $this->assertTrue(Hash::check('An0ther!Passw0rd#2', $existing->fresh()->password));
    }

    public function test_it_rejects_an_unknown_role(): void
    {
        $this->artisan('app:create-admin', [
            '--name' => 'Ops',
            '--email' => 'ops@test.local',
            '--password' => 'Str0ng!Passw0rd#1',
            '--role' => 'superuser',
        ])->assertExitCode(1);

        $this->assertSame(0, User::query()->where('email', 'ops@test.local')->count());
    }

    public function test_it_records_an_audit_entry(): void
    {
        $this->artisan('app:create-admin', [
            '--name' => 'Ops',
            '--email' => 'ops@test.local',
            '--password' => 'Str0ng!Passw0rd#1',
        ])->assertExitCode(0);

        $this->assertDatabaseHas('audit_logs', [
            'action' => 'user.created',
            'resource_type' => User::class,
        ]);
    }

    public function test_resetting_mfa_requires_an_explicit_password_recovery(): void
    {
        $existing = $this->user();
        app(EnableTwoFactorAuthentication::class)($existing);
        $existing->forceFill(['two_factor_confirmed_at' => now()])->save();
        $options = ['--name' => $existing->name, '--email' => $existing->email, '--password' => 'An0ther!Passw0rd#2'];
        $this->artisan('app:create-admin', $options + ['--reset-two-factor' => true])->assertFailed();
        $this->assertTrue($existing->fresh()->hasEnabledTwoFactorAuthentication());
        $this->artisan('app:create-admin', $options + ['--force' => true])->assertSuccessful();
        $this->assertTrue($existing->fresh()->hasEnabledTwoFactorAuthentication());
        $this->artisan('app:create-admin', $options + ['--force' => true, '--reset-two-factor' => true])->assertSuccessful();
        $this->assertFalse($existing->fresh()->hasEnabledTwoFactorAuthentication());
        $this->assertDatabaseHas('audit_logs', ['action' => 'auth.two_factor_reset', 'resource_id' => $existing->id]);
    }
}
