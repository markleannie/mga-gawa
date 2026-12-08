<?php

namespace App\Http\Controllers;

use App\Http\Resources\ContainerResource;
use App\Models\Application;
use App\Models\ContainerRecord;
use App\Services\ContainerService;
use Illuminate\Http\Request;

class ContainerController extends Controller
{
    public function index(Request $request)
    {
        $this->authorize('viewAny', ContainerRecord::class);

        // Never collect synchronously here. An unreachable host leaves observed_at
        // stale forever, so a per-request sync turned every page load into a full
        // SSH fan-out. The scheduler refreshes these snapshots instead.
        $records = ContainerRecord::query()
            ->visibleTo($request->user())
            ->orderBy('name')
            ->get();

        return $this->ok(ContainerResource::collection($records));
    }

    public function show(ContainerRecord $container)
    {
        $application = $this->boundApplication($container);
        $this->authorize('view', $application);

        return $this->ok(new ContainerResource($container));
    }

    public function restart(Request $request, ContainerRecord $container, ContainerService $service)
    {
        return $this->mutate($request, $container, $service, 'restart');
    }

    public function start(Request $request, ContainerRecord $container, ContainerService $service)
    {
        return $this->mutate($request, $container, $service, 'start');
    }

    public function stop(Request $request, ContainerRecord $container, ContainerService $service)
    {
        return $this->mutate($request, $container, $service, 'stop');
    }

    public function logs(ContainerRecord $container, ContainerService $service)
    {
        $application = $this->boundApplication($container);
        $this->authorize('view', $application);

        return $this->ok(['logs' => $service->logs($application)]);
    }

    private function mutate(Request $request, ContainerRecord $container, ContainerService $service, string $action)
    {
        $application = $this->boundApplication($container);
        $this->authorize($action, $application);
        $service->operate($application, $action, $request->user());

        return $this->ok(null, 'Container '.$action.' requested.');
    }

    private function boundApplication(ContainerRecord $container): Application
    {
        $application = $container->application;
        if (! $application || $application->docker_container !== $container->name) {
            abort(403, 'Container is not bound to an authorized application.');
        }

        return $application;
    }
}
