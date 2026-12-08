<?php

namespace App\Http\Controllers\Api\V1;

use App\Services\SyncService;
use Illuminate\Http\Request;

class SyncController
{
    public function __construct(private SyncService $sync) {}

    public function pull(Request $r)
    {
        $d = $r->validate(['cursor' => 'sometimes|integer|min:0', 'limit' => 'sometimes|integer|min:1|max:100']);

        return response()->json($this->sync->pull($r->user(), (int) ($d['cursor'] ?? 0), (int) ($d['limit'] ?? 50)));
    }

    public function push(Request $r)
    {
        $op = $r->validate(['operation_id' => 'required|uuid', 'entity' => 'required|in:portfolio,project,resume', 'action' => 'required|in:create,update,delete,restore', 'entity_id' => 'nullable|integer|min:1', 'revision' => 'nullable|integer|min:1', 'payload' => 'sometimes|array']);

        return response()->json(['data' => $this->sync->apply($r->user(), $op)]);
    }
}
