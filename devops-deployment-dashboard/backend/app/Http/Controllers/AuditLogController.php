<?php

namespace App\Http\Controllers;

use App\Http\Resources\AuditLogResource;
use App\Models\AuditLog;
use Illuminate\Http\Request;

class AuditLogController extends Controller
{
    public function index(Request $request)
    {
        $this->authorize('viewAny', AuditLog::class);
        $query = AuditLog::query()->with('user')->latest('created_at');
        if ($request->filled('action')) {
            $query->where('action', $request->string('action'));
        }

        return $this->ok(AuditLogResource::collection($query->paginate(50))->response()->getData(true));
    }
}
