<?php

namespace Database\Factories;

use App\Enums\ApplicationEnvironment;
use App\Enums\ApplicationStatus;
use App\Models\Application;
use App\Models\Server;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Str;

/**
 * @extends Factory<Application>
 */
class ApplicationFactory extends Factory
{
    public function definition(): array
    {
        $name = fake()->unique()->words(2, true).' API';

        return [
            'name' => $name,
            'slug' => Str::slug($name).'-'.Str::lower(Str::random(4)),
            'description' => 'Factory application',
            'branch' => 'main',
            'environment' => ApplicationEnvironment::Staging,
            'docker_container' => 'app-'.Str::lower(Str::random(6)),
            'docker_compose_file' => 'docker-compose.yml',
            'health_check_url' => 'https://example.test/health',
            'health_check_method' => 'GET',
            'health_check_timeout' => 5,
            'deployment_path' => '/opt/apps/'.Str::slug($name),
            'status' => ApplicationStatus::Unknown,
            'server_id' => Server::query()->first()?->id,
            'created_by' => User::query()->first()?->id,
            'is_demo' => false,
        ];
    }
}
