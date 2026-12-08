<?php

namespace App\Jobs;

use App\Enums\DeploymentStatus;
use App\Models\Deployment;
use App\Services\DeploymentFailure;
use App\Services\DeploymentRunner;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;
use Illuminate\Support\Facades\Log;

class RunDeploymentJob implements ShouldQueue
{
    use Queueable;

    public int $timeout = 1800;

    public int $tries = 1;

    public bool $failOnTimeout = true;

    public function __construct(public int $deploymentId) {}

    public function handle(DeploymentRunner $runner): void
    {
        $claimed = Deployment::query()->whereKey($this->deploymentId)
            ->where('status', DeploymentStatus::Queued)
            ->update(['status' => DeploymentStatus::Running, 'started_at' => now()]);
        if (! $claimed) {
            return;
        }
        $deployment = Deployment::query()->findOrFail($this->deploymentId);

        // Rethrow so Laravel records the failure in failed_jobs. The runner has
        // already persisted the failed status and error message by this point.
        $runner->run($deployment);
    }

    public function failed(\Throwable $e): void
    {
        app(DeploymentFailure::class)->mark($this->deploymentId, 'Deployment worker failed or timed out.');
        Log::error('deployment.job_failed', [
            'deployment_id' => $this->deploymentId,
            'error' => $e->getMessage(),
        ]);
    }
}
