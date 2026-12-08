<?php

namespace App\Services;

use App\Enums\DeploymentStatus;
use App\Models\Deployment;
use App\Models\DeploymentLog;
use App\Notifications\PlatformEventNotification;
use App\Services\Drivers\ServerDriverFactory;
use App\Services\GitHub\GitHubClient;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;
use RuntimeException;

class DeploymentRunner
{
    public function __construct(
        private ServerDriverFactory $drivers,
        private HealthCheckService $health,
        private NotificationDispatcher $notifications,
        private AuditLogger $audit,
        private GitHubClient $github,
        private RollbackService $rollbacks,
    ) {}

    public function run(Deployment $deployment): void
    {
        $deployment->load(['application.server', 'application.githubIntegration']);
        $application = $deployment->application;

        // Only a failed readiness check is worth undoing. Every other failure
        // happens before composeUp replaces the running container, so the last
        // good version is still serving and a rollback would achieve nothing.
        $rollbackWorthy = false;

        $deployment->update([
            'status' => DeploymentStatus::Running,
            'started_at' => now(),
        ]);
        $this->log($deployment, 'info', 'Deployment started');

        try {
            $server = $application->server;
            if (! $server) {
                throw new RuntimeException('Application has no server assigned.');
            }
            $driver = $this->drivers->for($server);

            PathGuard::deploymentPath($application->deployment_path);
            PathGuard::containerName((string) $application->docker_container);
            PathGuard::composeFile($application->docker_compose_file ?: 'docker-compose.yml');

            $this->log($deployment, 'info', 'Fetching repository');
            $git = $driver->fetchGit($server, $application, $deployment->branch, $deployment->commit_sha);
            $sha = $git['sha'];
            if ($deployment->commit_sha && ! hash_equals(strtolower($deployment->commit_sha), strtolower($sha))) {
                throw new RuntimeException('Driver returned a different commit than requested.');
            }
            $deployment->update([
                'commit_sha' => $sha,
                'commit_message' => $deployment->commit_message ?: $git['message'],
                'commit_author' => $deployment->commit_author ?: $git['author'],
            ]);
            $this->log($deployment, 'info', 'Repository fetched');

            if ($application->githubIntegration) {
                $run = $this->github->latestWorkflowRun($application->githubIntegration, $deployment->branch);
                if (is_array($run)) {
                    $this->log($deployment, 'info', 'GitHub Actions status: '.($run['conclusion'] ?? $run['status'] ?? 'unknown'));
                }
            }

            $short = substr((string) $sha, 0, 12) ?: 'latest';
            $version = 'v'.$short;
            $repository = $application->image_repository
                ?: PathGuard::imageRepository($application->docker_image ?: $application->slug);
            $imageTag = PathGuard::buildImageTag($repository, $short);
            $deployment->update(['version' => $version, 'image_tag' => $imageTag]);

            if (filled($application->test_command)) {
                $this->log($deployment, 'info', 'Running tests');
                $driver->runConfiguredTests($server, $application);
                $this->log($deployment, 'info', 'Tests passed');
            } else {
                $this->log($deployment, 'info', 'No allowlisted test command configured; skipping tests');
            }

            $this->log($deployment, 'info', 'Building and starting containers');
            $driver->composeUp($server, $application, $imageTag);
            $this->log($deployment, 'info', 'New container started');

            if (blank($application->health_check_url)) {
                $this->log($deployment, 'info', 'No health check URL configured; skipping verification');
            } else {
                $this->log($deployment, 'info', 'Running health check');
                $check = $this->health->waitUntilReady($application->fresh());
                if ($check->status->value !== 'healthy') {
                    $rollbackWorthy = true;
                    throw new RuntimeException('Health check did not pass.');
                }
                $this->log($deployment, 'info', 'Health check passed');
            }

            // image_repository stays the bare repository for the next deployment to
            // tag from; docker_image records the fully tagged reference now running.
            $application->update([
                'current_version' => $version,
                'image_repository' => $repository,
                'docker_image' => $imageTag,
            ]);

            $deployment->update([
                'status' => DeploymentStatus::Success,
                'finished_at' => now(),
                'duration' => $deployment->elapsedSeconds(),
            ]);
            $this->log($deployment, 'info', 'Deployment completed successfully');
            $this->audit->record('deployment.completed', $deployment->triggerer, Deployment::class, $deployment->id);
            $this->notifications->notifyApplication($application, PlatformEventNotification::deploymentFinished($deployment->fresh(['application'])));
        } catch (\Throwable $e) {
            Log::error('deployment.failed', [
                'deployment_id' => $deployment->id,
                'application_id' => $application->id,
                'error' => $e->getMessage(),
            ]);
            $this->log($deployment, 'error', 'Deployment failed: '.$e->getMessage());
            $deployment->update([
                'status' => DeploymentStatus::Failed,
                'error_message' => Str::limit($e->getMessage(), 500),
                'finished_at' => now(),
                'duration' => $deployment->elapsedSeconds(),
            ]);
            $this->audit->record('deployment.failed', $deployment->triggerer, Deployment::class, $deployment->id);
            $this->notifications->notifyApplication($application, PlatformEventNotification::deploymentFinished($deployment->fresh(['application'])));

            // Must run after the status is persisted as failed: RollbackService
            // refuses to queue while any deployment is still queued or running,
            // and the failed row is exactly the one it checks against.
            if ($rollbackWorthy) {
                $this->attemptAutoRollback($deployment, $e);
            }

            throw $e;
        }
    }

    /**
     * Restores the last known good image after a failed readiness check, so a
     * bad deploy cannot leave the application down with only a log line as
     * recourse. Failures here are recorded and swallowed: the deployment is
     * already marked failed, and the original exception must still reach the
     * worker so it lands in failed_jobs.
     */
    private function attemptAutoRollback(Deployment $deployment, \Throwable $cause): void
    {
        if (! config('devops.auto_rollback_on_failure')) {
            $this->log(
                $deployment,
                'warning',
                'Automatic rollback is disabled; the previous image is still tagged and can be restored from the deployment history.'
            );

            return;
        }

        try {
            $rollback = $this->rollbacks->queue($deployment->fresh(), null);
            $this->log($deployment, 'warning', 'Readiness check failed, so automatic rollback to deployment #'
                .$rollback->id.' was queued. Reason: '.$cause->getMessage());
        } catch (\Throwable $e) {
            $this->log($deployment, 'warning', 'Automatic rollback was not possible: '.$e->getMessage());
        }
    }

    private function log(Deployment $deployment, string $level, string $message): void
    {
        DeploymentLog::query()->create([
            'deployment_id' => $deployment->id,
            'level' => $level,
            'message' => $message,
            'logged_at' => now(),
        ]);
    }
}
