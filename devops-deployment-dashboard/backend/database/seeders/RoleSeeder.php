<?php

namespace Database\Seeders;

use App\Enums\RoleName;
use App\Models\Role;
use Illuminate\Database\Seeder;

class RoleSeeder extends Seeder
{
    public function run(): void
    {
        foreach ([
            RoleName::Admin->value => 'Administrator',
            RoleName::Developer->value => 'Developer',
            RoleName::Viewer->value => 'Viewer',
        ] as $name => $display) {
            Role::query()->updateOrCreate(['name' => $name], ['display_name' => $display]);
        }
    }
}
