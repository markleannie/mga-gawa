<?php

namespace App\Http\Controllers;

use App\Enums\DeploymentStatus;
use App\Enums\HealthStatus;
use App\Http\Resources\ApplicationResource;
use App\Http\Resources\DeploymentResource;
use App\Models\Application;
use App\Models\ContainerRecord;
use App\Models\Deployment;
use App\Models\Server;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    public function __invoke(Request $request)
    {
        $apps = Application::query()
            ->visibleTo($request->user())
            ->with(['latestHealthCheck', 'latestDeployment', 'server'])
            ->get();

        $isScoped = $request->user()->isDeveloper();
        $visibleAppIds = $apps->pluck('id');

        $containerQuery = ContainerRecord::query();
        $deploymentQuery = Deployment::query();
        if ($isScoped) {
            $containerQuery->whereIn('application_id', $visibleAppIds);
            $deploymentQuery->whereIn('application_id', $visibleAppIds);
        }

        $overview = [
            'applications' => $apps->count(),
            'running_containers' => $containerQuery
                ->where(function ($q) {
                    $q->where('status', 'like', '%running%')->orWhere('status', 'running');
                })->count(),
            'deployments_today' => (clone $deploymentQuery)->whereDate('created_at', today())->count(),
            'failed_deployments' => (clone $deploymentQuery)->where('status', DeploymentStatus::Failed)->whereDate('created_at', today())->count(),
            'healthy_applications' => $apps->filter(fn ($a) => $a->latestHealthCheck?->status === HealthStatus::Healthy)->count(),
            'unhealthy_applications' => $apps->filter(fn ($a) => $a->latestHealthCheck?->status === HealthStatus::Unhealthy)->count(),
        ];

        $server = Server::query()->orderBy('id')->first();

        return $this->ok([
            'overview' => $overview,
            'warnings' => $this->warnings($deploymentQuery),
            'server' => $server ? [
                'name' => $server->name,
                'is_demo' => $server->is_demo,
                'metrics' => $server->last_metrics ?? ['available' => false, 'reason' => 'Unavailable'],
                'collected_at' => $server->metrics_collected_at,
            ] : null,
            'applications' => ApplicationResource::collection($apps)->resolve(),
            'recent_deployments' => DeploymentResource::collection(
                $deploymentQuery
                    ->with(['application', 'triggerer'])
                    ->latest()
                    ->limit(10)
                    ->get()
            )->resolve(),
        ]);
    }

    /**
     * A deployment that stays queued means no worker is draining the queue, and
     * nothing else in the product surfaces that: the readiness probe only proves
     * the queue backend is reachable, and an empty queue looks identical to a
     * healthy one.
     *
     * @return list<array{code: string, message: string, count: int, oldest_seconds: int}>
     */
    private function warnings(Builder $deployments): array
    {
        $threshold = (int) config('devops.queue_stall_seconds', 300);

        $stalled = (clone $deployments)
            ->whereIn('status', [DeploymentStatus::Queued, DeploymentStatus::Pending])
            ->where('created_at', '<', now()->subSeconds($threshold))
            ->get(['id', 'created_at']);

        if ($stalled->isEmpty()) {
            return [];
        }

        $oldestSeconds = (int) $stalled->min('created_at')->diffInSeconds(now());

        return [[
            'code' => 'queue_stalled',
            'count' => $stalled->count(),
            'oldest_seconds' => $oldestSeconds,
            'message' => $stalled->count() === 1
                ? "A deployment has been queued for {$oldestSeconds}s with no worker picking it up. Check the queue container."
                : $stalled->count()." deployments have been queued for up to {$oldestSeconds}s with no worker picking them up. Check the queue container.",
        ]];
    }
}
