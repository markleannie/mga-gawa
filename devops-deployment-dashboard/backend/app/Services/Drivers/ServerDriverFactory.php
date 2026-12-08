<?php

namespace App\Services\Drivers;

use App\Enums\ServerDriver;
use App\Models\Server;
use RuntimeException;

class ServerDriverFactory
{
    public function for(Server $server): ServerDriverInterface
    {
        if (! $server) {
            throw new RuntimeException('No server was provided to the driver factory.');
        }

        return match ($server->driver) {
            ServerDriver::Ssh => app(RemoteSshDriver::class),
            ServerDriver::Local => app(LocalDockerDriver::class),
            ServerDriver::Fake => app(FakeServerDriver::class),
        };
    }

    public function default(): ServerDriverInterface
    {
        $name = (string) config('devops.server_driver', 'ssh');

        return match ($name) {
            'local' => app(LocalDockerDriver::class),
            'fake' => app(FakeServerDriver::class),
            'ssh' => app(RemoteSshDriver::class),
            default => throw new RuntimeException('Unknown server driver.'),
        };
    }
}
