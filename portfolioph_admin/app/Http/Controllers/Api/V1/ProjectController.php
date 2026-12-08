<?php

namespace App\Http\Controllers\Api\V1;

use App\Models\Portfolio;
use App\Models\PortfolioItem;
use App\Services\SyncService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Str;

class ProjectController
{
    public function __construct(private SyncService $sync) {}

    public function index(Portfolio $portfolio)
    {
        Gate::authorize('view', $portfolio);

        return response()->json(['data' => $portfolio->items()->where('type', 'project')->get()]);
    }

    public function show(Portfolio $portfolio, int $project)
    {
        Gate::authorize('view', $portfolio);

        return response()->json(['data' => $portfolio->items()->where('type', 'project')->findOrFail($project)]);
    }

    public function write(Request $r, Portfolio $portfolio, ?int $project = null)
    {
        Gate::authorize('update', $portfolio);
        if ($project) {
            PortfolioItem::withTrashed()->where('portfolio_id', $portfolio->id)->where('type', 'project')->findOrFail($project);
        }
        $action = $r->isMethod('delete') ? 'delete' : ($project ? 'update' : 'create');
        $data = $this->sync->apply($r->user(), ['operation_id' => $r->header('Idempotency-Key', Str::uuid()->toString()), 'entity' => 'project', 'action' => $action, 'entity_id' => $project, 'revision' => $r->input('revision'), 'payload' => array_merge($r->input('payload', []), ['portfolio_id' => $portfolio->id])]);

        return response()->json(['data' => $data], $action === 'create' ? 201 : 200);
    }
}
