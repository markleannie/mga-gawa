<?php

namespace App\Http\Resources;

use App\Models\ContainerRecord;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin ContainerRecord */
class ContainerResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'server_id' => $this->server_id,
            'application_id' => $this->application_id,
            'container_id' => $this->container_id,
            'name' => $this->name,
            'image' => $this->image,
            'status' => $this->status,
            'health' => $this->health,
            'cpu_percent' => $this->cpu_percent,
            'memory_usage_bytes' => $this->memory_usage_bytes,
            'network_rx_bytes' => $this->network_rx_bytes,
            'network_tx_bytes' => $this->network_tx_bytes,
            'container_created_at' => $this->container_created_at,
            'observed_at' => $this->observed_at,
            'stale' => $this->observed_at ? $this->observed_at->lt(now()->subMinutes(5)) : true,
        ];
    }
}
