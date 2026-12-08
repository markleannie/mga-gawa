<?php

namespace App\Console\Commands;

use App\Models\User;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;

class CreateAdmin extends Command
{
    protected $signature = 'admin:create {email} {--name=Administrator} {--role=admin}';

    protected $description = 'Explicitly provision a new administrator; never modify or promote an existing account.';

    public function handle(): int
    {
        if (! in_array($this->option('role'), ['admin', 'teacher', 'coordinator'], true)) {
            $this->error('Role must be admin, teacher, or coordinator.');

            return self::FAILURE;
        }
        $data = ['email' => strtolower(trim($this->argument('email'))), 'password' => $this->secret('New administrator password (12+ characters)')];
        $validation = Validator::make($data, ['email' => 'required|email|unique:users,email', 'password' => 'required|string|min:12|max:128']);
        if ($validation->fails()) {
            $this->error('Use a new email and a password between 12 and 128 characters.');

            return self::FAILURE;
        }
        User::create(['email' => $data['email'], 'name' => $this->option('name'), 'password' => Hash::make($data['password']), 'role' => $this->option('role'), 'is_active' => true]);
        $this->info('Administrator created.');

        return self::SUCCESS;
    }
}
