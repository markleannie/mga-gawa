<?php

namespace App\Console\Commands;

use App\Enums\DeploymentStatus;
use App\Models\Deployment;
use App\Services\DeploymentFailure;
use Illuminate\Console\Command;

class ReconcileDeploymentsCommand extends Command
{
    protected $signature = 'deployments:reconcile';

    protected $description = 'Fail abandoned deployments after their recovery deadline';

    public function handle(DeploymentFailure $failures): int
    {
        $count = 0;
        $queuedBefore = now()->subSeconds(max(3600, (int) config('devops.queued_expiry_seconds')));
        $runningBefore = now()->subSeconds(max(2100, (int) config('devops.running_expiry_seconds')));
        Deployment::query()->where(function ($query) use ($queuedBefore, $runningBefore) {
            $query->where(function ($queued) use ($queuedBefore) {
                $queued->where('status', DeploymentStatus::Queued)
                    ->where('created_at', '<', $queuedBefore);
            })->orWhere(function ($running) use ($runningBefore) {
                $running->where('status', DeploymentStatus::Running)
                    ->where('started_at', '<', $runningBefore);
            });
        })->each(function (Deployment $deployment) use ($failures, $queuedBefore, $runningBefore, &$count) {
            $count += (int) $failures->mark(
                $deployment->id,
                'Deployment exceeded its recovery deadline; inspect the host before retrying.',
                static fn (Deployment $locked): bool => ($locked->status === DeploymentStatus::Queued && $locked->created_at !== null && $locked->created_at < $queuedBefore) ||
                    ($locked->status === DeploymentStatus::Running && $locked->started_at !== null && $locked->started_at < $runningBefore),
            );
        });
        $this->info("Reconciled {$count} abandoned deployments.");

        return self::SUCCESS;
    }
}
