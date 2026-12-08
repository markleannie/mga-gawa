<?php

namespace App\Services;

use App\Enums\DeploymentStatus;
use App\Models\Deployment;
use App\Models\DeploymentLog;
use App\Notifications\PlatformEventNotification;
use App\Services\Drivers\ServerDriverFactory;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;
use RuntimeException;

class RollbackRunner
{
    public function __construct(
        private ServerDriverFactory $drivers,
        private HealthCheckService $health,
        private NotificationDispatcher $notifications,
        private AuditLogger $audit,
    ) {}

    public function run(Deployment $deployment, Deployment $previous): void
    {
        if (! $previous->isSuccessful() || blank($previous->image_tag)) {
            throw new RuntimeException('Rollback target is not a trusted successful deployment.');
        }

        $deployment->load(['application.server']);
        $application = $deployment->application;

        $deployment->update([
            'status' => DeploymentStatus::Running,
            'started_at' => now(),
        ]);
        $this->log($deployment, 'info', 'Rollback started');

        try {
            $server = $application->server;
            if (! $server) {
                throw new RuntimeException('Application has no server assigned.');
            }
            $driver = $this->drivers->for($server);

            $imageTag = PathGuard::imageTag((string) $previous->image_tag);
            $this->log($deployment, 'info', 'Restoring previous image');
            $driver->restoreImage($server, $application, $imageTag);
            $this->log($deployment, 'info', 'Previous container restored');

            if (blank($application->health_check_url)) {
                $this->log($deployment, 'info', 'No health check URL configured; skipping verification');
            } else {
                $check = $this->health->waitUntilReady($application->fresh());
                if ($check->status->value !== 'healthy') {
                    throw new RuntimeException('Health check did not pass after rollback.');
                }
                $this->log($deployment, 'info', 'Health check passed');
            }

            $application->update([
                'current_version' => $previous->version,
                'docker_image' => $imageTag,
            ]);

            $deployment->update([
                'status' => DeploymentStatus::RolledBack,
                'finished_at' => now(),
                'duration' => $deployment->elapsedSeconds(),
            ]);

            $this->log($deployment, 'info', 'Rollback completed successfully');
            $this->audit->record('rollback.completed', $deployment->triggerer, Deployment::class, $deployment->id);
            $this->notifications->notifyApplication($application, PlatformEventNotification::rollbackCompleted($deployment->fresh(['application'])));
        } catch (\Throwable $e) {
            Log::error('rollback.failed', [
                'deployment_id' => $deployment->id,
                'application_id' => $application->id,
                'error' => $e->getMessage(),
            ]);
            $this->log($deployment, 'error', 'Rollback failed: '.$e->getMessage());
            $deployment->update([
                'status' => DeploymentStatus::Failed,
                'error_message' => Str::limit($e->getMessage(), 500),
                'finished_at' => now(),
                'duration' => $deployment->elapsedSeconds(),
            ]);
            $this->audit->record('rollback.failed', $deployment->triggerer, Deployment::class, $deployment->id);
            $this->notifications->notifyApplication($application, PlatformEventNotification::rollbackCompleted($deployment->fresh(['application'])));
            throw $e;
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
