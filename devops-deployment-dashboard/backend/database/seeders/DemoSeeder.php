<?php

namespace Database\Seeders;

use App\Enums\ApplicationEnvironment;
use App\Enums\ApplicationStatus;
use App\Enums\DeploymentStatus;
use App\Enums\HealthStatus;
use App\Enums\RoleName;
use App\Enums\ServerDriver;
use App\Models\Application;
use App\Models\AuditLog;
use App\Models\Deployment;
use App\Models\DeploymentLog;
use App\Models\HealthCheck;
use App\Models\Role;
use App\Models\Server;
use App\Models\User;
use Illuminate\Database\Seeder;

class DemoSeeder extends Seeder
{
    public function run(): void
    {
        $adminRole = Role::query()->where('name', RoleName::Admin)->firstOrFail();
        $devRole = Role::query()->where('name', RoleName::Developer)->firstOrFail();
        $viewerRole = Role::query()->where('name', RoleName::Viewer)->firstOrFail();

        $admin = User::query()->updateOrCreate(
            ['email' => 'admin@demo.local'],
            ['name' => 'Demo Admin', 'password' => 'ChangeMeAdmin!23', 'role_id' => $adminRole->id],
        );
        $developer = User::query()->updateOrCreate(
            ['email' => 'developer@demo.local'],
            ['name' => 'Demo Developer', 'password' => 'ChangeMeDev!234', 'role_id' => $devRole->id],
        );
        $viewer = User::query()->updateOrCreate(
            ['email' => 'viewer@demo.local'],
            ['name' => 'Demo Viewer', 'password' => 'ChangeMeView!23', 'role_id' => $viewerRole->id],
        );

        $server = Server::query()->updateOrCreate(
            ['host' => 'demo.invalid', 'ssh_port' => 22],
            [
                'name' => '[DEMO] Seeded host — not a production server',
                'ssh_user' => 'deploy',
                'driver' => ServerDriver::Fake,
                'status' => 'unavailable',
                'is_demo' => true,
                'last_metrics' => [
                    'available' => false,
                    'cpu_percent' => null,
                    'memory_percent' => null,
                    'disk_percent' => null,
                    'load' => null,
                    'uptime_seconds' => null,
                    'reason' => 'Unavailable',
                    'docker' => ['available' => false, 'reason' => 'Unavailable'],
                ],
            ],
        );

        $apps = [
            ['name' => 'Portfolio API', 'slug' => 'portfolio-api', 'container' => 'portfolio-api', 'port' => 8081],
            ['name' => 'Job Platform API', 'slug' => 'job-platform-api', 'container' => 'job-platform-api', 'port' => 8082],
            ['name' => 'Helpdesk API', 'slug' => 'helpdesk-api', 'container' => 'helpdesk-api', 'port' => 8083],
        ];

        foreach ($apps as $index => $meta) {
            $application = Application::query()->updateOrCreate(
                ['slug' => $meta['slug']],
                [
                    'name' => $meta['name'],
                    'description' => 'Seeded demo application. Not a live production workload.',
                    'repository_url' => 'https://github.com/example/'.$meta['slug'],
                    'repository_owner' => 'example',
                    'repository_name' => $meta['slug'],
                    'branch' => 'main',
                    'environment' => ApplicationEnvironment::Production,
                    'docker_image' => $meta['slug'].':demo',
                    'image_repository' => $meta['slug'],
                    'docker_container' => $meta['container'],
                    'docker_compose_file' => 'docker-compose.yml',
                    'health_check_url' => null,
                    'deployment_path' => '/opt/apps/'.$meta['slug'],
                    'port' => $meta['port'],
                    'status' => ApplicationStatus::Unknown,
                    'current_version' => 'v2.4.'.($index + 1),
                    'server_id' => $server->id,
                    'created_by' => $admin->id,
                    'is_demo' => true,
                ],
            );
            $application->assignedUsers()->syncWithoutDetaching([$developer->id]);

            if ($application->deployments()->exists()) {
                continue;
            }

            $success = Deployment::query()->create([
                'application_id' => $application->id,
                'version' => 'v2.4.'.$index,
                'commit_sha' => str_repeat((string) ($index + 1), 40),
                'commit_message' => 'Seeded historical deploy',
                'commit_author' => 'demo',
                'branch' => 'main',
                'status' => DeploymentStatus::Success,
                'trigger_source' => 'seed',
                'triggered_by' => $admin->id,
                'image_tag' => $meta['slug'].':v2.4.'.$index,
                'started_at' => now()->subHours(6),
                'finished_at' => now()->subHours(6)->addMinutes(4),
                'duration' => 240,
            ]);
            Deployment::query()->create([
                'application_id' => $application->id,
                'version' => 'v2.4.'.($index + 1),
                'commit_sha' => str_repeat((string) ($index + 2), 40),
                'commit_message' => 'Seeded current demo version',
                'commit_author' => 'demo',
                'branch' => 'main',
                'status' => DeploymentStatus::Success,
                'trigger_source' => 'seed',
                'triggered_by' => $developer->id,
                'image_tag' => $meta['slug'].':v2.4.'.($index + 1),
                'started_at' => now()->subHour(),
                'finished_at' => now()->subHour()->addMinutes(3),
                'duration' => 180,
            ]);
            DeploymentLog::query()->create([
                'deployment_id' => $success->id,
                'level' => 'info',
                'message' => 'Seeded log line — not captured from a live host',
                'logged_at' => now()->subHours(6),
            ]);
            HealthCheck::query()->create([
                'application_id' => $application->id,
                'status' => HealthStatus::Unknown,
                'failure_reason' => 'No health check URL configured on seeded demo app',
                'checked_at' => now(),
            ]);
        }

        if (AuditLog::query()->where('action', 'seed.completed')->exists()) {
            return;
        }

        AuditLog::query()->create([
            'user_id' => $admin->id,
            'action' => 'seed.completed',
            'resource_type' => 'system',
            'resource_id' => null,
            'ip_address' => '127.0.0.1',
            'user_agent' => 'seeder',
            'metadata' => ['note' => 'Demo dataset. Not production activity.'],
            'created_at' => now(),
        ]);

        unset($viewer);
    }
}
