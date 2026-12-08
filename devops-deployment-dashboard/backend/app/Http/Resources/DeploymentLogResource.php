<?php

namespace App\Http\Resources;

use App\Models\DeploymentLog;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin DeploymentLog */
class DeploymentLogResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'level' => $this->level,
            'message' => $this->message,
            'logged_at' => $this->logged_at,
        ];
    }
}
