<?php

namespace App\Jobs;

use App\Enums\DeploymentStatus;
use App\Models\Deployment;
use App\Services\DeploymentFailure;
use App\Services\RollbackRunner;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;
use Illuminate\Support\Facades\Log;

class RunRollbackJob implements ShouldQueue
{
    use Queueable;

    public int $timeout = 1800;

    public int $tries = 1;

    public bool $failOnTimeout = true;

    public function __construct(public int $deploymentId, public int $previousDeploymentId) {}

    public function handle(RollbackRunner $runner): void
    {
        $claimed = Deployment::query()->whereKey($this->deploymentId)
            ->where('status', DeploymentStatus::Queued)
            ->update(['status' => DeploymentStatus::Running, 'started_at' => now()]);
        if (! $claimed) {
            return;
        }
        $deployment = Deployment::query()->findOrFail($this->deploymentId);
        $previous = Deployment::query()->findOrFail($this->previousDeploymentId);

        // Rethrow so Laravel records the failure in failed_jobs; the runner has
        // already persisted the failed status and error message.
        $runner->run($deployment, $previous);
    }

    public function failed(\Throwable $e): void
    {
        app(DeploymentFailure::class)->mark($this->deploymentId, 'Deployment worker failed or timed out.');
        Log::error('rollback.job_failed', [
            'deployment_id' => $this->deploymentId,
            'previous_deployment_id' => $this->previousDeploymentId,
            'error' => $e->getMessage(),
        ]);
    }
}
