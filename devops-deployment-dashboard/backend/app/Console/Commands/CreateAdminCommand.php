<?php

namespace App\Console\Commands;

use App\Enums\RoleName;
use App\Models\Role;
use App\Models\User;
use App\Services\AuditLogger;
use App\Support\PasswordPolicy;
use Database\Seeders\RoleSeeder;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Validator;
use Laravel\Fortify\Actions\DisableTwoFactorAuthentication;

class CreateAdminCommand extends Command
{
    protected $signature = 'app:create-admin
        {--name= : Display name; prompted for when omitted}
        {--email= : Login email; prompted for when omitted}
        {--password= : Password; prompted for when omitted}
        {--role=admin : Role to create}
        {--reset-two-factor : Clear MFA while resetting an existing account}
        {--force : Reset the password when the email already exists}';

    protected $description = 'Create an administrator account, or recover access by resetting an existing one';

    public function handle(AuditLogger $audit): int
    {
        // The entrypoint seeds roles, but a database restored from a dump or
        // created by hand can still be empty, and this is the documented way out
        // of that state. Seeding here means the command never fails on a missing
        // role the way an admin creating a user through the API would.
        $this->callSilent('db:seed', ['--class' => RoleSeeder::class, '--force' => true]);

        $role = RoleName::tryFrom($this->option('role'));
        if (! $role) {
            $this->error("Unknown role '{$this->option('role')}'.");

            return self::FAILURE;
        }

        $roleRecord = Role::query()->where('name', $role)->first();
        if (! $roleRecord) {
            $this->error("Role '{$role->value}' does not exist.");

            return self::FAILURE;
        }

        if ($this->option('reset-two-factor') && ! $this->option('force')) {
            $this->error('--reset-two-factor requires --force and a new password.');

            return self::FAILURE;
        }

        $name = $this->option('name') ?: $this->ask('Name');
        $email = $this->option('email') ?: $this->ask('Email');
        // secret() so the password is not echoed or captured in shell history.
        $password = $this->option('password') ?: $this->secret('Password');

        $validator = Validator::make(
            ['name' => $name, 'email' => $email, 'password' => $password],
            [
                'name' => ['required', 'string', 'max:120'],
                'email' => ['required', 'email'],
                'password' => ['required', 'string', ...PasswordPolicy::rules()],
            ]
        );

        if ($validator->fails()) {
            foreach ($validator->errors()->all() as $message) {
                $this->error($message);
            }

            return self::FAILURE;
        }

        if (! Role::query()->where('name', $role)->exists()) {
            $this->error("Role '{$role->value}' does not exist.");

            return self::FAILURE;
        }

        $existing = User::query()->where('email', $email)->first();

        if ($existing && ! $this->option('force')) {
            $this->error("A user with {$email} already exists. Re-run with --force to reset the password.");

            return self::FAILURE;
        }

        if ($existing) {
            $existing->update(['password' => $password, 'role_id' => $roleRecord->id]);
            if ($this->option('reset-two-factor')) {
                app(DisableTwoFactorAuthentication::class)($existing);
                $audit->record('auth.two_factor_reset', $existing, User::class, $existing->id, ['source' => 'artisan']);
            }
            $user = $existing->fresh();
            $this->info("Reset the password and set the role to '{$role->value}' for {$email}.");
        } else {
            // 'password' is cast to hashed, so a plain string is correct here.
            $user = User::query()->create([
                'name' => $name,
                'email' => $email,
                'password' => $password,
                'role_id' => $roleRecord->id,
            ]);
            $this->info("Created '{$role->value}' {$email}.");
        }

        $audit->record('user.created', $user, User::class, $user->id, ['source' => 'artisan']);

        $this->line('Sign in through the dashboard. The password is never echoed back.');

        return self::SUCCESS;
    }
}
