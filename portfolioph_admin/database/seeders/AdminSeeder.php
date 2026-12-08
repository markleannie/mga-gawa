<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class AdminSeeder extends Seeder
{
    public function run(): void
    {
        if (! app()->environment('local') || ! config('portfolioph.demo') || ! str_contains((string) config('database.connections.'.config('database.default').'.database'), 'demo')) {
            throw new \RuntimeException('Demo seeding requires local environment, explicit opt-in, and a separate database containing demo in its name.');
        }
        $email = env('PORTFOLIOPH_DEMO_EMAIL');
        $password = env('PORTFOLIOPH_DEMO_PASSWORD');
        if (! $email || ! $password || strlen($password) < 12) {
            throw new \RuntimeException('Provide demo email and a password of at least 12 characters.');
        }
        if (User::withTrashed()->where('email', $email)->exists()) {
            return;
        }
        User::create(['email' => $email, 'name' => 'Demo User', 'password' => Hash::make($password), 'role' => 'user', 'is_active' => true]);
    }
}
