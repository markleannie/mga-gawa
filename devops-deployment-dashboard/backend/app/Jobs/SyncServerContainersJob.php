<?php

namespace App\Jobs;

use App\Models\Application;
use App\Models\ContainerRecord;
use App\Models\Server;
use App\Services\Drivers\ServerDriverFactory;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;
use Illuminate\Support\Facades\Log;

class SyncServerContainersJob implements ShouldQueue
{
    use Queueable;

    public int $timeout = 900;

    public function handle(ServerDriverFactory $factory): void
    {
        Server::query()->each(function (Server $server) use ($factory) {
            try {
                $driver = $factory->for($server);
                $containers = $driver->listContainers($server);
            } catch (\Throwable $e) {
                // An unreachable host must not abort the sweep. Snapshot rows keep
                // their last observed values so the UI can show them as stale.
                Log::warning('containers.sync_failed', [
                    'server_id' => $server->id,
                    'error' => $e->getMessage(),
                ]);

                return;
            }

            $this->persist($server, $containers);
        });
    }

    /**
     * @param  list<array<string, mixed>>  $containers
     */
    private function persist(Server $server, array $containers): void
    {
        if ($containers === []) {
            return;
        }

        // Resolve every container name to its application in one query rather
        // than one query per container.
        $names = array_values(array_unique(array_filter(array_map(
            fn (array $row) => $row['name'] ?? null,
            $containers
        ))));

        $applications = Application::query()
            ->where('server_id', $server->id)
            ->whereIn('docker_container', $names)
            ->pluck('id', 'docker_container');

        $observedAt = now();

        foreach ($containers as $row) {
            $name = $row['name'] ?? 'unknown';

            ContainerRecord::query()->updateOrCreate(
                ['server_id' => $server->id, 'name' => $name],
                [
                    'application_id' => $applications[$name] ?? null,
                    'container_id' => $row['container_id'] ?? '',
                    'image' => $row['image'] ?? null,
                    'status' => $row['status'] ?? 'unknown',
                    'health' => $row['health'] ?? ($row['state'] ?? 'unknown'),
                    'cpu_percent' => $row['cpu_percent'] ?? null,
                    'memory_usage_bytes' => $row['memory_usage_bytes'] ?? null,
                    'network_rx_bytes' => $row['network_rx_bytes'] ?? null,
                    'network_tx_bytes' => $row['network_tx_bytes'] ?? null,
                    'container_created_at' => $row['created'] ?? null,
                    'observed_at' => $observedAt,
                ],
            );
        }
    }
}
