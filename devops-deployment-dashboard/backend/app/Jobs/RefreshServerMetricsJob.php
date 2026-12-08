<?php

namespace App\Jobs;

use App\Models\Server;
use App\Services\Drivers\ServerDriverFactory;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;

class RefreshServerMetricsJob implements ShouldQueue
{
    use Queueable;

    public function handle(ServerDriverFactory $factory): void
    {
        Server::query()->each(function (Server $server) use ($factory) {
            try {
                $driver = $factory->for($server);
                $metrics = $driver->hostMetrics($server);
                $docker = $driver->dockerStatus($server);
                $server->update([
                    'last_metrics' => array_merge($metrics, ['docker' => $docker]),
                    'metrics_collected_at' => now(),
                    'status' => ($metrics['available'] ?? false) ? 'online' : 'unavailable',
                ]);
            } catch (\Throwable) {
                $server->update([
                    'status' => 'unavailable',
                    'metrics_collected_at' => now(),
                ]);
            }
        });
    }
}
