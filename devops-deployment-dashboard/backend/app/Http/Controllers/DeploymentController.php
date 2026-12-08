<?php

namespace App\Http\Controllers;

use App\Http\Resources\DeploymentLogResource;
use App\Http\Resources\DeploymentResource;
use App\Models\Deployment;
use App\Services\RollbackService;
use Illuminate\Http\Request;

class DeploymentController extends Controller
{
    public function index(Request $request)
    {
        $this->authorize('viewAny', Deployment::class);
        $query = Deployment::query()->with(['application', 'triggerer']);
        if ($request->user()->isDeveloper()) {
            $query->whereHas('application.assignedUsers', fn ($q) => $q->where('users.id', $request->user()->id));
        }
        if ($request->filled('status')) {
            $query->where('status', $request->string('status'));
        }
        if ($request->filled('application_id')) {
            $query->where('application_id', $request->integer('application_id'));
        }

        return $this->ok(DeploymentResource::collection($query->latest()->orderByDesc('id')->paginate(20))->response()->getData(true));
    }

    public function show(Deployment $deployment)
    {
        $this->authorize('view', $deployment);

        return $this->ok(new DeploymentResource($deployment->load(['application', 'triggerer'])));
    }

    public function logs(Request $request, Deployment $deployment)
    {
        $this->authorize('view', $deployment);
        $query = $deployment->logs()->orderBy('logged_at');
        if ($request->filled('q')) {
            $query->where('message', 'like', '%'.$request->string('q').'%');
        }
        if ($request->filled('level')) {
            $query->where('level', $request->string('level'));
        }

        $limit = min(2000, max(1, $request->integer('limit', 1000)));

        // The most recent lines matter most, so take the tail and re-order for
        // display rather than streaming an unbounded result set.
        $logs = $query->reorder('logged_at', 'desc')->orderByDesc('id')
            ->limit($limit)->get()->reverse()->values();

        return $this->ok(DeploymentLogResource::collection($logs));
    }

    public function rollback(Request $request, Deployment $deployment, RollbackService $rollbacks)
    {
        $this->authorize('rollback', $deployment);
        $queued = $rollbacks->queue($deployment, $request->user());

        return $this->accepted(new DeploymentResource($queued->load('triggerer')), 'Rollback queued.');
    }
}
