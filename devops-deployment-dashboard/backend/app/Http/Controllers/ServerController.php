<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreServerRequest;
use App\Http\Resources\ServerResource;
use App\Jobs\RefreshServerMetricsJob;
use App\Models\Server;
use App\Services\AuditLogger;
use App\Services\Drivers\ServerDriverFactory;
use Illuminate\Http\Request;

class ServerController extends Controller
{
    public function index(Request $request)
    {
        $this->authorize('viewAny', Server::class);

        return $this->ok(ServerResource::collection(Server::query()->orderBy('name')->paginate(20))->response()->getData(true));
    }

    public function store(StoreServerRequest $request, AuditLogger $audit)
    {
        $server = Server::query()->create($request->validated() + ['is_demo' => false, 'status' => 'unknown']);
        $audit->record('server.created', $request->user(), Server::class, $server->id);

        return $this->ok(new ServerResource($server), 'Server registered.', 201);
    }

    public function show(Server $server)
    {
        $this->authorize('view', $server);

        return $this->ok(new ServerResource($server));
    }

    public function update(StoreServerRequest $request, Server $server, AuditLogger $audit)
    {
        $this->authorize('update', $server);
        $data = $request->validated();
        if (blank($data['ssh_private_key'] ?? null)) {
            unset($data['ssh_private_key']);
        }
        $server->update($data);
        $audit->record('server.updated', $request->user(), Server::class, $server->id);

        return $this->ok(new ServerResource($server->fresh()));
    }

    public function destroy(Request $request, Server $server, AuditLogger $audit)
    {
        $this->authorize('delete', $server);
        $server->delete();
        $audit->record('server.deleted', $request->user(), Server::class, $server->id);

        return $this->ok(null, 'Server removed.');
    }

    public function metrics(Server $server, ServerDriverFactory $factory)
    {
        $this->authorize('view', $server);
        try {
            $live = $factory->for($server)->hostMetrics($server);
            $docker = $factory->for($server)->dockerStatus($server);
            $server->update([
                'last_metrics' => array_merge($live, ['docker' => $docker]),
                'metrics_collected_at' => now(),
            ]);
        } catch (\Throwable) {
            $live = ['available' => false, 'reason' => 'Unavailable'];
        }

        return $this->ok([
            'metrics' => $server->fresh()->last_metrics ?? $live,
            'collected_at' => $server->fresh()->metrics_collected_at,
        ]);
    }

    public function refresh()
    {
        $this->authorize('create', Server::class);
        RefreshServerMetricsJob::dispatch();

        return $this->accepted(null, 'Metrics refresh queued.');
    }
}
