<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Requests\StorePortfolioRequest;
use App\Http\Requests\UpdatePortfolioRequest;
use App\Models\Portfolio;
use App\Services\SyncService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Str;

class PortfolioController
{
    public function __construct(private SyncService $sync) {}

    public function index(Request $r)
    {
        return response()->json(['data' => Portfolio::where('user_id', $r->user()->id)->orderBy('id')->paginate(50)]);
    }

    public function show(Portfolio $portfolio)
    {
        Gate::authorize('view', $portfolio);

        return response()->json(['data' => $portfolio]);
    }

    private function write(Request $r, string $action, ?Portfolio $p = null)
    {
        if ($p) {
            Gate::authorize($action === 'restore' ? 'restore' : 'update', $p);
        }
        if ($r->hasHeader('Idempotency-Key')) {
            validator(['key' => $r->header('Idempotency-Key')], ['key' => 'required|uuid'])->validate();
        }
        $result = $this->sync->apply($r->user(), ['operation_id' => $r->header('Idempotency-Key', Str::uuid()->toString()), 'entity' => 'portfolio', 'action' => $action, 'entity_id' => $p?->id, 'revision' => $r->input('revision'), 'payload' => $r->only(['title', 'slug', 'description', 'status', 'images', 'template_id', 'is_public', 'custom_url'])]);

        return response()->json(['data' => $result], $action === 'create' ? 201 : 200);
    }

    public function store(StorePortfolioRequest $r)
    {
        return $this->write($r, 'create');
    }

    public function update(UpdatePortfolioRequest $r, Portfolio $portfolio)
    {
        return $this->write($r, 'update', $portfolio);
    }

    public function destroy(Request $r, Portfolio $portfolio)
    {
        return $this->write($r, 'delete', $portfolio);
    }

    public function restore(Request $r, int $id)
    {
        return $this->write($r, 'restore', Portfolio::withTrashed()->findOrFail($id));
    }
}
