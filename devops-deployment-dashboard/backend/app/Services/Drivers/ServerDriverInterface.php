<?php

namespace App\Services\Drivers;

use App\Models\Application;
use App\Models\Server;

interface ServerDriverInterface
{
    public function hostMetrics(Server $server): array;

    public function dockerStatus(Server $server): array;

    /**
     * @return list<array<string, mixed>>
     */
    public function listContainers(Server $server): array;

    /**
     * @return array<string, mixed>
     */
    public function containerDetails(Server $server, string $containerName): array;

    public function startContainer(Server $server, string $containerName): void;

    public function stopContainer(Server $server, string $containerName): void;

    public function restartContainer(Server $server, string $containerName): void;

    public function containerLogs(Server $server, string $containerName, int $tail = 200): string;

    /**
     * @return array{sha: string, message: string, author: string}
     */
    public function fetchGit(Server $server, Application $application, string $branch, ?string $sha = null): array;

    public function runConfiguredTests(Server $server, Application $application): void;

    public function composeUp(Server $server, Application $application, string $imageTag): void;

    public function restoreImage(Server $server, Application $application, string $imageTag): void;
}
