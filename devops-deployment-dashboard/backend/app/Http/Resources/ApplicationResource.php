<?php

namespace App\Http\Resources;

use App\Models\Application;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin Application */
class ApplicationResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'slug' => $this->slug,
            'description' => $this->description,
            'repository_url' => $this->repository_url,
            'repository_owner' => $this->repository_owner,
            'repository_name' => $this->repository_name,
            'branch' => $this->branch,
            'environment' => $this->environment?->value,
            'docker_image' => $this->docker_image,
            'image_repository' => $this->image_repository,
            'docker_container' => $this->docker_container,
            'docker_compose_file' => $this->docker_compose_file,
            'health_check_url' => $this->health_check_url,
            'health_check_method' => $this->health_check_method,
            'health_check_timeout' => $this->health_check_timeout,
            'health_check_interval' => $this->health_check_interval,
            'deployment_path' => $this->deployment_path,
            'port' => $this->port,
            'status' => $this->status?->value,
            'current_version' => $this->current_version,
            'test_command' => $this->test_command,
            'server' => $this->whenLoaded('server', fn () => $this->server ? new ServerResource($this->server) : null),
            'is_demo' => $this->is_demo,
            'github' => $this->whenLoaded('githubIntegration', function () {
                $g = $this->githubIntegration;
                if (! $g) {
                    return null;
                }

                return [
                    'repository_owner' => $g->repository_owner,
                    'repository_name' => $g->repository_name,
                    'default_branch' => $g->default_branch,
                    'webhook_enabled' => $g->webhook_enabled,
                    'has_token' => $g->hasToken(),
                    'has_webhook_secret' => $g->hasWebhookSecret(),
                    'last_synced_at' => $g->last_synced_at,
                ];
            }),
            'latest_health' => $this->whenLoaded('latestHealthCheck', function () {
                $h = $this->latestHealthCheck;
                if (! $h) {
                    return null;
                }

                return [
                    'status' => $h->status?->value,
                    'http_status' => $h->http_status,
                    'latency_ms' => $h->latency_ms,
                    'failure_reason' => $h->failure_reason,
                    'checked_at' => $h->checked_at,
                ];
            }),
            'latest_deployment' => $this->whenLoaded('latestDeployment', fn () => $this->latestDeployment ? new DeploymentResource($this->latestDeployment) : null),
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
