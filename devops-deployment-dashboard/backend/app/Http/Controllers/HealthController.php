<?php

namespace App\Http\Controllers;

use App\Http\Resources\ApplicationResource;
use App\Models\Application;
use App\Services\HealthCheckService;
use Illuminate\Http\Request;

class HealthController extends Controller
{
    public function index()
    {
        $this->authorize('viewAny', Application::class);
        $apps = Application::query()
            ->visibleTo(request()->user())
            ->with('latestHealthCheck')
            ->orderBy('name')
            ->get();

        return $this->ok($apps->map(fn (Application $app) => [
            'application' => new ApplicationResource($app),
            'health' => $app->latestHealthCheck ? [
                'status' => $app->latestHealthCheck->status?->value,
                'http_status' => $app->latestHealthCheck->http_status,
                'latency_ms' => $app->latestHealthCheck->latency_ms,
                'failure_reason' => $app->latestHealthCheck->failure_reason,
                'checked_at' => $app->latestHealthCheck->checked_at,
            ] : ['status' => 'unknown'],
        ]));
    }

    public function check(Request $request, Application $application, HealthCheckService $health)
    {
        $this->authorize('view', $application);
        $result = $health->check($application);

        return $this->ok([
            'status' => $result->status->value,
            'http_status' => $result->http_status,
            'latency_ms' => $result->latency_ms,
            'failure_reason' => $result->failure_reason,
            'checked_at' => $result->checked_at,
        ]);
    }
}
