<?php

namespace Tests\Feature;

use App\Enums\DeploymentStatus;
use App\Jobs\RunDeploymentJob;
use App\Models\Deployment;
use App\Services\DeploymentFailure;
use App\Services\DeploymentService;
use App\Services\Drivers\FakeServerDriver;
use App\Services\HealthCheckService;
use Illuminate\Contracts\Bus\Dispatcher;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Queue;
use Tests\TestCase;

class DeploymentRecoveryTest extends TestCase
{
    public function test_queued_revision_and_branch_survive_configuration_changes(): void
    {
        Queue::fake();
        $user = $this->user();
        $application = $this->applicationFor($user, overrides: ['branch' => 'release']);
        $sha = str_repeat('a', 40);
        $deployment = app(DeploymentService::class)->queue($application, $user, 'webhook', $sha);
        $application->update(['branch' => 'main']);
        app()->call([new RunDeploymentJob($deployment->id), 'handle']);
        $this->assertSame($sha, $deployment->fresh()->commit_sha);
        $this->assertSame('release', $deployment->fresh()->branch);
        $this->assertContains('fetch:release', app(FakeServerDriver::class)->operations);
        $this->assertStringEndsWith(':'.substr($sha, 0, 12), $deployment->fresh()->image_tag);
    }

    public function test_dispatch_failure_persists_failure_and_allows_another_deployment(): void
    {
        $user = $this->user();
        $application = $this->applicationFor($user);
        $this->mock(Dispatcher::class)->shouldReceive('dispatch')->twice()->andThrow(new \RuntimeException('Queue unavailable'));
        $first = app(DeploymentService::class)->queue($application, $user);
        $second = app(DeploymentService::class)->queue($application, $user);
        $this->assertSame(DeploymentStatus::Failed, $first->status);
        $this->assertSame(DeploymentStatus::Failed, $second->status);
    }

    public function test_failed_callback_does_not_overwrite_success(): void
    {
        $user = $this->user();
        $deployment = app(DeploymentService::class)->queue($this->applicationFor($user), $user);
        (new RunDeploymentJob($deployment->id))->failed(new \RuntimeException('late failure'));
        $this->assertSame(DeploymentStatus::Success, $deployment->fresh()->status);
    }

    public function test_failed_callback_releases_a_running_deployment(): void
    {
        Queue::fake();
        $user = $this->user();
        $deployment = app(DeploymentService::class)->queue($this->applicationFor($user), $user);
        $deployment->update(['status' => DeploymentStatus::Running, 'started_at' => now()]);
        (new RunDeploymentJob($deployment->id))->failed(new \RuntimeException('timeout'));
        $this->assertSame(DeploymentStatus::Failed, $deployment->fresh()->status);
        $this->assertNotNull($deployment->fresh()->finished_at);
    }

    public function test_reconciliation_expires_abandoned_records_and_late_jobs_do_nothing(): void
    {
        Queue::fake();
        $user = $this->user();
        $deployment = app(DeploymentService::class)->queue($this->applicationFor($user), $user);
        $deployment->forceFill(['created_at' => now()->subHours(2)])->save();
        $this->artisan('deployments:reconcile')->assertSuccessful();
        $this->assertSame(DeploymentStatus::Failed, $deployment->fresh()->status);
        app()->call([new RunDeploymentJob($deployment->id), 'handle']);
        $this->assertSame([], app(FakeServerDriver::class)->operations);
    }

    public function test_readiness_waits_through_startup_failure(): void
    {
        config(['devops.readiness_window_seconds' => 3, 'devops.readiness_interval_seconds' => 1]);
        $this->fakeHttp(['*' => Http::sequence()->push('starting', 503)->push('ok', 200)]);
        $check = app(HealthCheckService::class)->waitUntilReady($this->applicationFor($this->user()));
        $this->assertSame('healthy', $check->status->value);
        Http::assertSentCount(2);
    }

    public function test_deployment_index_breaks_timestamp_ties_and_logs_return_the_recent_tail(): void
    {
        Queue::fake();
        $user = $this->user();
        $application = $this->applicationFor($user);
        $first = app(DeploymentService::class)->queue($application, $user);
        app(DeploymentFailure::class)->mark($first->id, 'fixture');
        $second = app(DeploymentService::class)->queue($application, $user);
        $second->forceFill(['created_at' => $first->created_at])->save();
        $this->actingAs($user)->getJson('/api/deployments')->assertJsonPath('data.data.0.id', $second->id);
        foreach ([1, 2, 3] as $offset) {
            $second->logs()->create(['level' => 'info', 'message' => 'line '.$offset, 'logged_at' => now()->addSeconds($offset)]);
        }
        $this->getJson('/api/deployments/'.$second->id.'/logs?limit=2')
            ->assertJsonCount(2, 'data')->assertJsonPath('data.0.message', 'line 2')->assertJsonPath('data.1.message', 'line 3');
    }

    public function test_elapsed_duration_is_an_unsigned_integer_and_clock_skew_is_clamped(): void
    {
        $this->freezeTime();
        $deployment = new Deployment;
        $this->assertNull($deployment->elapsedSeconds());
        $deployment->started_at = now()->subSeconds(3);
        $this->assertSame(3, $deployment->elapsedSeconds());
        $deployment->started_at = now()->addSecond();
        $this->assertSame(0, $deployment->elapsedSeconds());
    }

    public function test_reconciliation_does_not_expire_a_job_claimed_after_the_initial_scan(): void
    {
        Queue::fake();
        $user = $this->user();
        $deployment = app(DeploymentService::class)->queue($this->applicationFor($user), $user);
        $deployment->forceFill(['created_at' => now()->subHours(2)])->save();
        Deployment::retrieved(function ($record) use ($deployment) {
            if ($record->id === $deployment->id && $record->status === DeploymentStatus::Queued) {
                Deployment::query()->whereKey($record->id)->update([
                    'status' => DeploymentStatus::Running, 'started_at' => now(),
                ]);
            }
        });
        $this->artisan('deployments:reconcile')->assertSuccessful();
        $this->assertSame(DeploymentStatus::Running, $deployment->fresh()->status);
    }
}
