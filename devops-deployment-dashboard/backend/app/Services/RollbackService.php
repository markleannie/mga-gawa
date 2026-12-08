<?php

namespace App\Services;

use App\Enums\DeploymentStatus;
use App\Jobs\RunRollbackJob;
use App\Models\Application;
use App\Models\Deployment;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;

class RollbackService
{
    public function __construct(private AuditLogger $audit) {}

    /**
     * $actor is nullable because a deployment that failed its readiness check
     * queues its own rollback; nobody pressed the button for that one.
     */
    public function queue(Deployment $current, ?User $actor = null): Deployment
    {
        $result = DB::transaction(function () use ($current, $actor): array {
            $application = $current->application;

            $application = Application::query()->lockForUpdate()->findOrFail($application->id);

            $inFlight = $application->deployments()
                ->whereIn('status', [DeploymentStatus::Queued, DeploymentStatus::Running])
                ->lockForUpdate()
                ->first();

            if ($inFlight) {
                throw ValidationException::withMessages([
                    'deployment' => 'A deployment is already in progress for this application.',
                ]);
            }

            // Roll back the deployment the caller actually asked about. Anchoring
            // on the bound row keeps repeated rollbacks possible; selecting the
            // global "current" pair made the second rollback impossible.
            $previous = $application->deployments()
                ->where('status', DeploymentStatus::Success)
                ->whereNotNull('image_tag')
                ->where('id', '<', $current->id)
                ->latest('id')
                ->first();

            if (! $previous) {
                throw ValidationException::withMessages([
                    'deployment' => 'No previous successful deployment is available to roll back.',
                ]);
            }

            $deployment = $application->deployments()->create([
                'version' => $previous->version,
                'commit_sha' => $previous->commit_sha,
                'commit_message' => 'Rollback to '.$previous->version,
                'commit_author' => $actor?->name ?? 'Automatic rollback',
                'branch' => $application->branch,
                'status' => DeploymentStatus::Queued,
                'trigger_source' => 'rollback',
                'triggered_by' => $actor?->id,
                'image_tag' => $previous->image_tag,
                'rolled_back_from_id' => $current->id,
            ]);

            $this->audit->record('rollback.executed', $actor, Deployment::class, $deployment->id, [
                'previous_deployment_id' => $previous->id,
            ]);

            return [$deployment, $previous->id];
        });

        [$deployment, $previousId] = $result;

        // Dispatched after commit so the worker cannot observe an uncommitted row.
        // Guarded for the same reason as DeploymentService: on the synchronous
        // driver the job runs inline and a failed rollback would otherwise escape
        // as a 500, even though the rollback row is already persisted.
        try {
            RunRollbackJob::dispatch($deployment->id, $previousId);
        } catch (\Throwable $e) {
            app(DeploymentFailure::class)->mark($deployment->id, 'Deployment could not be dispatched or completed.');
            Log::error('rollback.dispatch_failed', [
                'deployment_id' => $deployment->id,
                'error' => $e->getMessage(),
            ]);
        }

        return $deployment->fresh();
    }
}
