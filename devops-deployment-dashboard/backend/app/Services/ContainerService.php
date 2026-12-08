<?php

namespace App\Services;

use App\Models\Application;
use App\Models\User;
use App\Notifications\PlatformEventNotification;
use App\Services\Drivers\ServerDriverFactory;
use Illuminate\Validation\ValidationException;
use RuntimeException;

class ContainerService
{
    public function __construct(
        private ServerDriverFactory $drivers,
        private AuditLogger $audit,
        private NotificationDispatcher $notifications,
    ) {}

    public function operate(Application $application, string $action, User $actor): void
    {
        if (! in_array($action, ['start', 'stop', 'restart'], true)) {
            throw new RuntimeException('Unsupported container action.');
        }
        $name = $application->docker_container;
        if (blank($name)) {
            throw ValidationException::withMessages(['container' => 'Application has no mapped container.']);
        }

        $driver = $this->drivers->for($application->server);
        match ($action) {
            'start' => $driver->startContainer($application->server, $name),
            'stop' => $driver->stopContainer($application->server, $name),
            'restart' => $driver->restartContainer($application->server, $name),
        };

        $this->audit->record('container.'.$action, $actor, Application::class, $application->id, [
            'container' => $name,
        ]);

        if ($action === 'stop') {
            $this->notifications->notifyApplication(
                $application,
                PlatformEventNotification::containerStopped($application, $name),
            );
        }
    }

    public function logs(Application $application, int $tail = 200): string
    {
        $name = $application->docker_container;
        if (blank($name)) {
            return '';
        }

        return $this->drivers->for($application->server)->containerLogs($application->server, $name, $tail);
    }
}
