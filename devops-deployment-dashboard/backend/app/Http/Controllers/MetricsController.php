<?php

namespace App\Http\Controllers;

use App\Models\Server;
use App\Services\Drivers\ServerDriverFactory;

class MetricsController extends Controller
{
    public function __invoke(ServerDriverFactory $factory)
    {
        $servers = Server::query()->get()->map(function (Server $server) use ($factory) {
            try {
                $metrics = $factory->for($server)->hostMetrics($server);
                $docker = $factory->for($server)->dockerStatus($server);
            } catch (\Throwable) {
                $metrics = ['available' => false, 'reason' => 'Unavailable'];
                $docker = ['available' => false, 'reason' => 'Unavailable'];
            }

            return [
                'id' => $server->id,
                'name' => $server->name,
                'is_demo' => $server->is_demo,
                'metrics' => $metrics,
                'docker' => $docker,
            ];
        });

        return $this->ok($servers);
    }
}
