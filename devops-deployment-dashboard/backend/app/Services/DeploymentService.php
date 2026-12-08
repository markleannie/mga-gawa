<?php

namespace App\Services;

use App\Enums\DeploymentStatus;
use App\Jobs\RunDeploymentJob;
use App\Models\Application;
use App\Models\Deployment;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;

class DeploymentService
{
    public function __construct(private AuditLogger $audit) {}

    public function queue(
        Application $application,
        ?User $actor,
        string $source = 'manual',
        ?string $sha = null,
        ?string $message = null,
        ?string $author = null,
    ): Deployment {
        $deployment = DB::transaction(function () use ($application, $actor, $source, $sha, $message, $author): Deployment {
            $application = Application::query()->lockForUpdate()->findOrFail($application->id);

            // Two rapid clicks would otherwise queue two jobs that run the same
            // git and compose sequence concurrently in one working directory.
            $inFlight = $application->deployments()
                ->whereIn('status', [DeploymentStatus::Queued, DeploymentStatus::Running])
                ->lockForUpdate()
                ->first();

            if ($inFlight) {
                throw ValidationException::withMessages([
                    'deployment' => 'A deployment is already in progress for this application.',
                ]);
            }

            $deployment = $application->deployments()->create([
                'commit_sha' => $sha,
                'commit_message' => $message,
                'commit_author' => $author,
                'branch' => $application->branch,
                'status' => DeploymentStatus::Queued,
                'trigger_source' => $source,
                'triggered_by' => $actor?->id,
            ]);

            $this->audit->record('deployment.started', $actor, Deployment::class, $deployment->id, [
                'application_id' => $application->id,
                'source' => $source,
            ]);

            return $deployment;
        });

        Log::info('deployment.queued', ['deployment_id' => $deployment->id]);

        // Dispatched only after the transaction committed, so the worker can never
        // pick up a row that this transaction later rolled back. On the synchronous
        // queue driver the job runs inline, and the runner rethrows to signal
        // failure to the worker. That must not escape into the HTTP response: the
        // deployment is already persisted as failed, and the caller is owed a 202.
        try {
            RunDeploymentJob::dispatch($deployment->id);
        } catch (\Throwable $e) {
            app(DeploymentFailure::class)->mark($deployment->id, 'Deployment could not be dispatched or completed.');
            Log::error('deployment.dispatch_failed', [
                'deployment_id' => $deployment->id,
                'error' => $e->getMessage(),
            ]);
        }

        return $deployment->fresh();
    }
}
