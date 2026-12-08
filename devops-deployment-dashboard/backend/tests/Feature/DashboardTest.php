<?php

namespace Tests\Feature;

use App\Enums\DeploymentStatus;
use App\Enums\RoleName;
use App\Models\Application;
use App\Models\ContainerRecord;
use App\Models\Deployment;
use Tests\TestCase;

class DashboardTest extends TestCase
{
    public function test_admin_sees_all_counters(): void
    {
        $admin = $this->user();
        $app = $this->applicationFor($admin);
        $this->deploymentFor($app, DeploymentStatus::Success);
        $this->deploymentFor($app, DeploymentStatus::Failed);
        $this->containerFor($app, 'running');

        $this->actingAs($admin)->getJson('/api/dashboard')
            ->assertOk()
            ->assertJsonPath('data.overview.applications', 1)
            ->assertJsonPath('data.overview.running_containers', 1)
            ->assertJsonPath('data.overview.deployments_today', 2)
            ->assertJsonPath('data.overview.failed_deployments', 1);
    }

    public function test_developer_counters_are_scoped_to_assigned_applications(): void
    {
        $admin = $this->user();
        $developer = $this->user(RoleName::Developer);

        $mine = $this->applicationFor($admin, overrides: [
            'name' => 'Mine',
            'docker_container' => 'mine',
        ]);
        $mine->assignedUsers()->attach($developer->id);
        $this->deploymentFor($mine, DeploymentStatus::Success);
        $this->containerFor($mine, 'running');

        $theirs = $this->applicationFor($admin, overrides: [
            'name' => 'Theirs',
            'docker_container' => 'theirs',
        ]);
        $this->deploymentFor($theirs, DeploymentStatus::Success);
        $this->containerFor($theirs, 'running');

        $this->actingAs($developer)->getJson('/api/dashboard')
            ->assertOk()
            ->assertJsonPath('data.overview.applications', 1)
            ->assertJsonPath('data.overview.running_containers', 1)
            ->assertJsonPath('data.overview.deployments_today', 1)
            ->assertJsonCount(1, 'data.recent_deployments');
    }

    private function deploymentFor(Application $application, DeploymentStatus $status): Deployment
    {
        return Deployment::query()->create([
            'application_id' => $application->id,
            'version' => 'v1',
            'branch' => 'main',
            'status' => $status,
            'trigger_source' => 'manual',
        ]);
    }

    public function test_a_deployment_stuck_in_the_queue_raises_a_warning(): void
    {
        $admin = $this->user();
        $app = $this->applicationFor($admin);

        $stuck = $this->deploymentFor($app, DeploymentStatus::Queued);
        $stuck->forceFill(['created_at' => now()->subMinutes(12)])->save();

        $this->actingAs($admin)->getJson('/api/dashboard')
            ->assertOk()
            ->assertJsonPath('data.warnings.0.code', 'queue_stalled')
            ->assertJsonPath('data.warnings.0.count', 1);
    }

    public function test_a_recently_queued_deployment_is_not_a_warning(): void
    {
        $admin = $this->user();
        $app = $this->applicationFor($admin);
        $this->deploymentFor($app, DeploymentStatus::Queued);

        $this->actingAs($admin)->getJson('/api/dashboard')
            ->assertOk()
            ->assertJsonPath('data.warnings', []);
    }

    public function test_a_slow_deployment_does_not_warn_about_the_queue(): void
    {
        $admin = $this->user();
        $app = $this->applicationFor($admin);

        // Running means a worker picked it up, however long it has been going.
        $running = $this->deploymentFor($app, DeploymentStatus::Running);
        $running->forceFill(['created_at' => now()->subMinutes(30)])->save();

        $this->actingAs($admin)->getJson('/api/dashboard')
            ->assertOk()
            ->assertJsonPath('data.warnings', []);
    }

    public function test_queue_warnings_are_scoped_for_developers(): void
    {
        $admin = $this->user();
        $developer = $this->user(RoleName::Developer);

        $mine = $this->applicationFor($admin, overrides: [
            'name' => 'Mine',
            'docker_container' => 'mine',
        ]);
        $mine->assignedUsers()->attach($developer->id);
        $stuck = $this->deploymentFor($mine, DeploymentStatus::Queued);
        $stuck->forceFill(['created_at' => now()->subMinutes(12)])->save();

        $theirs = $this->applicationFor($admin, overrides: [
            'name' => 'Theirs',
            'docker_container' => 'theirs',
        ]);
        $theirStuck = $this->deploymentFor($theirs, DeploymentStatus::Queued);
        $theirStuck->forceFill(['created_at' => now()->subMinutes(12)])->save();

        $this->actingAs($developer)->getJson('/api/dashboard')
            ->assertOk()
            ->assertJsonPath('data.warnings.0.count', 1);
    }

    private function containerFor(Application $application, string $status): ContainerRecord
    {
        return ContainerRecord::query()->create([
            'server_id' => $application->server_id,
            'application_id' => $application->id,
            'container_id' => 'c-'.$application->id,
            'name' => $application->docker_container,
            'status' => $status,
            'health' => 'unknown',
            'observed_at' => now(),
        ]);
    }
}
