<?php

namespace App\Http\Resources;

use App\Models\Deployment;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin Deployment */
class DeploymentResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'application_id' => $this->application_id,
            'application' => $this->whenLoaded('application', fn () => [
                'id' => $this->application->id,
                'name' => $this->application->name,
                'is_demo' => $this->application->is_demo,
            ]),
            'version' => $this->version,
            'commit_sha' => $this->commit_sha,
            'commit_message' => $this->commit_message,
            'commit_author' => $this->commit_author,
            'branch' => $this->branch,
            'status' => $this->status?->value,
            'trigger_source' => $this->trigger_source,
            'triggered_by' => $this->whenLoaded('triggerer', fn () => $this->triggerer?->name),
            'image_tag' => $this->image_tag,
            'started_at' => $this->started_at,
            'finished_at' => $this->finished_at,
            'duration' => $this->duration,
            'error_message' => $this->error_message,
            'created_at' => $this->created_at,
        ];
    }
}
