<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        // Production administrator provisioning uses the explicit admin:create command.
        if (app()->environment('local') && config('portfolioph.demo')) {
            $this->call([AdminSeeder::class, DemoDataSeeder::class]);
        }
    }
}
