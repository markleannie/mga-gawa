<?php

namespace App\Http\Resources;

use App\Models\Server;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin Server */
class ServerResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $metrics = $this->last_metrics ?? [];

        return [
            'id' => $this->id,
            'name' => $this->name,
            'host' => $this->host,
            'ssh_port' => $this->ssh_port,
            'ssh_user' => $this->ssh_user,
            'has_ssh_key' => filled($this->getRawOriginal('ssh_private_key') ?? $this->ssh_private_key),
            'has_fingerprint' => filled($this->host_fingerprint),
            'driver' => $this->driver?->value,
            'status' => $this->status,
            'is_demo' => $this->is_demo,
            'metrics' => [
                'available' => $metrics['available'] ?? false,
                'cpu_percent' => $metrics['cpu_percent'] ?? null,
                'memory_percent' => $metrics['memory_percent'] ?? null,
                'disk_percent' => $metrics['disk_percent'] ?? null,
                'load' => $metrics['load'] ?? null,
                'uptime_seconds' => $metrics['uptime_seconds'] ?? null,
                'docker' => $metrics['docker'] ?? ['available' => false, 'reason' => 'Unavailable'],
                'collected_at' => $this->metrics_collected_at,
            ],
            'created_at' => $this->created_at,
        ];
    }
}
