<?php

namespace App\Services\Drivers;

use App\Models\Application;
use App\Models\Server;
use App\Services\PathGuard;
use RuntimeException;

class FakeServerDriver implements ServerDriverInterface
{
    /** @var list<string> */
    public array $operations = [];

    public bool $failNext = false;

    public ?array $forcedMetrics = null;

    private int $fetches = 0;

    public function hostMetrics(Server $server): array
    {
        if ($this->forcedMetrics !== null) {
            return $this->forcedMetrics;
        }

        return [
            'available' => false,
            'cpu_percent' => null,
            'memory_percent' => null,
            'disk_percent' => null,
            'load' => null,
            'uptime_seconds' => null,
            'reason' => 'Unavailable',
        ];
    }

    public function dockerStatus(Server $server): array
    {
        return [
            'available' => false,
            'running' => false,
            'reason' => 'Unavailable',
        ];
    }

    public function listContainers(Server $server): array
    {
        return [];
    }

    public function containerDetails(Server $server, string $containerName): array
    {
        return [
            'name' => PathGuard::containerName($containerName),
            'available' => false,
            'status' => 'unknown',
            'reason' => 'Unavailable',
        ];
    }

    public function startContainer(Server $server, string $containerName): void
    {
        $this->record('start', PathGuard::containerName($containerName));
    }

    public function stopContainer(Server $server, string $containerName): void
    {
        $this->record('stop', PathGuard::containerName($containerName));
    }

    public function restartContainer(Server $server, string $containerName): void
    {
        $this->record('restart', PathGuard::containerName($containerName));
    }

    public function containerLogs(Server $server, string $containerName, int $tail = 200): string
    {
        PathGuard::containerName($containerName);

        return '';
    }

    public function fetchGit(Server $server, Application $application, string $branch, ?string $sha = null): array
    {
        $this->record('fetch', PathGuard::gitRef($branch));

        // Each fetch advances the simulated repository, so successive deployments
        // of the same branch yield distinct commit shas (and therefore distinct
        // image tags), mirroring a real branch that gains a commit per deploy.
        $this->fetches++;

        return [
            'sha' => $sha ?? sha1('commit-'.$this->fetches.'-'.hrtime(true)),
            'message' => 'test commit',
            'author' => 'tester',
        ];
    }

    public function runConfiguredTests(Server $server, Application $application): void
    {
        $this->record('test', $application->slug);
        if ($this->failNext) {
            $this->failNext = false;
            throw new RuntimeException('Tests failed.');
        }
    }

    public function composeUp(Server $server, Application $application, string $imageTag): void
    {
        $this->record('compose_up', PathGuard::imageTag($imageTag));
        if ($this->failNext) {
            $this->failNext = false;
            throw new RuntimeException('Compose up failed.');
        }
    }

    public function restoreImage(Server $server, Application $application, string $imageTag): void
    {
        $this->record('restore', PathGuard::imageTag($imageTag));
    }

    private function record(string $op, string $target): void
    {
        $this->operations[] = $op.':'.$target;
    }
}
