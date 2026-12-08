<?php

namespace Tests\Feature;

use App\Enums\DeploymentStatus;
use App\Enums\HealthStatus;
use App\Models\Deployment;
use App\Services\Drivers\FakeServerDriver;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class DeploymentTest extends TestCase
{
    public function test_deployment_succeeds_only_after_health_check(): void
    {
        $this->fakeHttp([
            'https://example.test/health' => Http::response(['ok' => true], 200),
        ]);

        $admin = $this->user();
        $application = $this->applicationFor($admin);

        $this->actingAs($admin)->postJson('/api/applications/'.$application->id.'/deploy')
            ->assertStatus(202);

        $deployment = Deployment::query()->first();
        $this->assertSame(DeploymentStatus::Success, $deployment->status);
        $this->assertTrue($deployment->logs()->where('message', 'Health check passed')->exists());

        $driver = app(FakeServerDriver::class);
        $this->assertNotEmpty($driver->operations);
    }

    public function test_deployment_fails_when_health_check_fails(): void
    {
        $this->fakeHttp([
            'https://example.test/health' => Http::response('down', 503),
        ]);

        $admin = $this->user();
        $application = $this->applicationFor($admin);

        $this->actingAs($admin)->postJson('/api/applications/'.$application->id.'/deploy')
            ->assertStatus(202);

        $deployment = Deployment::query()->first();
        $this->assertSame(DeploymentStatus::Failed, $deployment->status);
        $this->assertSame(HealthStatus::Unhealthy, $application->fresh()->latestHealthCheck->status);
    }

    public function test_rollback_uses_previous_successful_image(): void
    {
        $this->fakeHttp([
            'https://example.test/health' => Http::response(['ok' => true], 200),
        ]);

        $admin = $this->user();
        $application = $this->applicationFor($admin);

        Deployment::query()->create([
            'application_id' => $application->id,
            'version' => 'v1',
            'branch' => 'main',
            'status' => DeploymentStatus::Success,
            'trigger_source' => 'manual',
            'triggered_by' => $admin->id,
            'image_tag' => 'test-app:v1',
        ]);
        $current = Deployment::query()->create([
            'application_id' => $application->id,
            'version' => 'v2',
            'branch' => 'main',
            'status' => DeploymentStatus::Success,
            'trigger_source' => 'manual',
            'triggered_by' => $admin->id,
            'image_tag' => 'test-app:v2',
        ]);

        $this->actingAs($admin)->postJson('/api/deployments/'.$current->id.'/rollback')
            ->assertStatus(202);

        $rollback = Deployment::query()->latest('id')->first();
        $this->assertSame(DeploymentStatus::RolledBack, $rollback->status);
        $this->assertSame('test-app:v1', $application->fresh()->docker_image);

        $driver = app(FakeServerDriver::class);
        $this->assertTrue(collect($driver->operations)->contains(fn ($op) => str_starts_with($op, 'restore:test-app:v1')));
    }

    public function test_rollback_leaves_successful_history_intact(): void
    {
        $this->fakeHttp([
            'https://example.test/health' => Http::response(['ok' => true], 200),
        ]);

        $admin = $this->user();
        $application = $this->applicationFor($admin);

        $first = $this->successfulDeployment($application, $admin, 'v1', 'test-app:v1');
        $second = $this->successfulDeployment($application, $admin, 'v2', 'test-app:v2');

        $this->actingAs($admin)->postJson('/api/deployments/'.$second->id.'/rollback')
            ->assertStatus(202);

        // The record that was rolled back from must keep its Success status so a
        // second rollback still has history to select from.
        $this->assertSame(DeploymentStatus::Success, $second->fresh()->status);
        $this->assertSame(DeploymentStatus::Success, $first->fresh()->status);

        $this->actingAs($admin)->postJson('/api/deployments/'.$second->id.'/rollback')
            ->assertStatus(202);

        $this->assertSame(2, Deployment::query()->where('trigger_source', 'rollback')->count());
    }

    public function test_rollback_targets_the_bound_deployment_not_the_latest(): void
    {
        $this->fakeHttp([
            'https://example.test/health' => Http::response(['ok' => true], 200),
        ]);

        $admin = $this->user();
        $application = $this->applicationFor($admin);

        $this->successfulDeployment($application, $admin, 'v1', 'test-app:v1');
        $second = $this->successfulDeployment($application, $admin, 'v2', 'test-app:v2');
        $this->successfulDeployment($application, $admin, 'v3', 'test-app:v3');

        // Rolling back v2 must restore v1, not v2's neighbour v3.
        $this->actingAs($admin)->postJson('/api/deployments/'.$second->id.'/rollback')
            ->assertStatus(202);

        $rollback = Deployment::query()->where('trigger_source', 'rollback')->latest('id')->first();
        $this->assertSame('test-app:v1', $rollback->image_tag);
        $this->assertSame($second->id, $rollback->rolled_back_from_id);
    }

    public function test_image_tag_does_not_compound_across_deployments(): void
    {
        $this->fakeHttp([
            'https://example.test/health' => Http::response(['ok' => true], 200),
        ]);

        $admin = $this->user();
        $application = $this->applicationFor($admin, overrides: ['image_repository' => 'test-app']);

        $tags = [];

        foreach ([1, 2, 3] as $_) {
            $this->actingAs($admin)->postJson('/api/applications/'.$application->id.'/deploy')
                ->assertStatus(202);

            $tags[] = Deployment::query()->latest('id')->value('image_tag');
        }

        foreach ($tags as $tag) {
            $this->assertSame(1, substr_count((string) $tag, ':'), 'Tag compounded: '.$tag);
        }

        $this->assertCount(3, array_unique($tags));
        $this->assertSame('test-app', $application->fresh()->image_repository);

        // The bare repository must survive as a bare repository, otherwise the next
        // deployment would append a tag to a tag. docker_image keeps the full
        // reference because it is what the UI shows as running.
        $fresh = $application->fresh();
        $this->assertSame('test-app', $fresh->image_repository);
        $this->assertStringStartsWith('test-app:', (string) $fresh->docker_image);
        $this->assertSame($tags[2], $fresh->docker_image);
    }

    public function test_deployment_succeeds_without_a_health_check_url(): void
    {
        $admin = $this->user();
        $application = $this->applicationFor($admin, overrides: ['health_check_url' => null]);

        $this->actingAs($admin)->postJson('/api/applications/'.$application->id.'/deploy')
            ->assertStatus(202);

        $deployment = Deployment::query()->latest('id')->first();
        $this->assertSame(DeploymentStatus::Success, $deployment->status);
        $this->assertTrue($deployment->logs()->where('message', 'like', '%skipping verification%')->exists());
    }

    public function test_concurrent_deploy_is_rejected(): void
    {
        $this->fakeHttp([
            'https://example.test/health' => Http::response(['ok' => true], 200),
        ]);

        $admin = $this->user();
        $application = $this->applicationFor($admin);

        // Leave a deployment in flight, then a second deploy must be refused
        // rather than running the same git and compose sequence concurrently.
        Deployment::query()->create([
            'application_id' => $application->id,
            'branch' => 'main',
            'status' => DeploymentStatus::Running,
            'trigger_source' => 'manual',
            'triggered_by' => $admin->id,
        ]);

        $this->actingAs($admin)->postJson('/api/applications/'.$application->id.'/deploy')
            ->assertStatus(422);
    }

    private function successfulDeployment($application, $admin, string $version, string $tag): Deployment
    {
        return Deployment::query()->create([
            'application_id' => $application->id,
            'version' => $version,
            'branch' => 'main',
            'status' => DeploymentStatus::Success,
            'trigger_source' => 'manual',
            'triggered_by' => $admin->id,
            'image_tag' => $tag,
        ]);
    }

    public function test_rollback_rejected_without_previous_success(): void
    {
        $admin = $this->user();
        $application = $this->applicationFor($admin);
        $current = Deployment::query()->create([
            'application_id' => $application->id,
            'version' => 'v1',
            'branch' => 'main',
            'status' => DeploymentStatus::Success,
            'trigger_source' => 'manual',
            'triggered_by' => $admin->id,
            'image_tag' => 'test-app:v1',
        ]);

        $this->actingAs($admin)->postJson('/api/deployments/'.$current->id.'/rollback')
            ->assertStatus(422);
    }

    public function test_failed_readiness_check_restores_the_previous_image(): void
    {
        // The container is already replaced by the time the check runs, so the
        // runner has to undo it rather than leave the broken version serving.
        // First response fails the deploy, second passes the rollback's own
        // verification of the restored image.
        $this->fakeHttp([
            'https://example.test/health' => Http::sequence()
                ->push('down', 503)
                ->push(['ok' => true], 200)
                ->dontFailWhenEmpty(),
        ]);

        $admin = $this->user();
        $application = $this->applicationFor($admin);
        $this->successfulDeployment($application, $admin, 'v1', 'test-app:v1');

        $this->actingAs($admin)->postJson('/api/applications/'.$application->id.'/deploy')
            ->assertStatus(202);

        $failed = Deployment::query()->where('status', DeploymentStatus::Failed)->firstOrFail();
        $this->assertTrue($failed->logs()->where('level', 'warning')
            ->where('message', 'like', '%automatic rollback%')->exists());

        $rollback = Deployment::query()->where('trigger_source', 'rollback')->firstOrFail();
        $this->assertSame(DeploymentStatus::RolledBack, $rollback->status);
        $this->assertSame($failed->id, $rollback->rolled_back_from_id);
        $this->assertSame('test-app:v1', $rollback->image_tag);
        $this->assertNull($rollback->triggered_by, 'An automatic rollback has no human actor.');

        $driver = app(FakeServerDriver::class);
        $this->assertTrue(collect($driver->operations)->contains(fn ($op) => str_starts_with($op, 'restore:test-app:v1')));
        $this->assertSame('test-app:v1', $application->fresh()->docker_image);
    }

    public function test_failed_readiness_check_without_history_does_not_roll_back(): void
    {
        $this->fakeHttp([
            'https://example.test/health' => Http::response('down', 503),
        ]);

        $admin = $this->user();
        $application = $this->applicationFor($admin);

        $this->actingAs($admin)->postJson('/api/applications/'.$application->id.'/deploy')
            ->assertStatus(202);

        $this->assertSame(DeploymentStatus::Failed, Deployment::query()->firstOrFail()->status);
        $this->assertSame(0, Deployment::query()->where('trigger_source', 'rollback')->count());
    }

    public function test_auto_rollback_can_be_disabled(): void
    {
        config(['devops.auto_rollback_on_failure' => false]);

        $this->fakeHttp([
            'https://example.test/health' => Http::response('down', 503),
        ]);

        $admin = $this->user();
        $application = $this->applicationFor($admin);
        $this->successfulDeployment($application, $admin, 'v1', 'test-app:v1');

        $this->actingAs($admin)->postJson('/api/applications/'.$application->id.'/deploy')
            ->assertStatus(202);

        $this->assertSame(0, Deployment::query()->where('trigger_source', 'rollback')->count());
    }

    public function test_a_rollback_that_fails_does_not_mask_the_deployment_failure(): void
    {
        $this->fakeHttp([
            'https://example.test/health' => Http::response('down', 503),
        ]);

        $admin = $this->user();
        $application = $this->applicationFor($admin);
        // A previous success with no image tag is not a trusted rollback target,
        // so RollbackService refuses and the attempt is recorded, not thrown.
        $this->successfulDeployment($application, $admin, 'v1', 'test-app:v1');
        Deployment::query()->latest('id')->first()->update(['image_tag' => null]);

        $this->actingAs($admin)->postJson('/api/applications/'.$application->id.'/deploy')
            ->assertStatus(202);

        $failed = Deployment::query()->where('status', DeploymentStatus::Failed)->firstOrFail();
        $this->assertTrue($failed->logs()->where('level', 'warning')
            ->where('message', 'like', '%not possible%')->exists());
    }

    public function test_a_failure_before_the_container_is_replaced_does_not_roll_back(): void
    {
        $this->fakeHttp([
            'https://example.test/health' => Http::response(['ok' => true], 200),
        ]);

        $admin = $this->user();
        $application = $this->applicationFor($admin);
        $this->successfulDeployment($application, $admin, 'v1', 'test-app:v1');

        // composeUp throws, so the running container was never replaced and the
        // currently deployed version is still healthy.
        app(FakeServerDriver::class)->failNext = true;

        $this->actingAs($admin)->postJson('/api/applications/'.$application->id.'/deploy')
            ->assertStatus(202);

        $this->assertSame(DeploymentStatus::Failed, Deployment::query()->where('status', DeploymentStatus::Failed)->firstOrFail()->status);
        $this->assertSame(0, Deployment::query()->where('trigger_source', 'rollback')->count());
    }
}
