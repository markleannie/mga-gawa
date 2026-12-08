<?php

namespace App\Services;

use App\Models\AuditLog;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

class AuditLogger
{
    /**
     * Auditing must never be able to fail a mutation that already committed, so
     * storage errors are logged and swallowed. The return value is null in that
     * case, so callers that need the row must handle it.
     */
    public function record(
        string $action,
        ?User $user = null,
        ?string $resourceType = null,
        ?int $resourceId = null,
        array $metadata = [],
    ): ?AuditLog {
        $request = request();

        try {
            return $this->write($action, $user, $resourceType, $resourceId, $metadata, $request);
        } catch (\Throwable $e) {
            Log::error('audit.write_failed', [
                'action' => $action,
                'resource_type' => $resourceType,
                'resource_id' => $resourceId,
                'error' => $e->getMessage(),
            ]);

            return null;
        }
    }

    private function write(
        string $action,
        ?User $user,
        ?string $resourceType,
        ?int $resourceId,
        array $metadata,
        ?Request $request,
    ): AuditLog {
        return AuditLog::query()->create([
            'user_id' => $user?->id,
            'action' => $action,
            'resource_type' => $resourceType,
            'resource_id' => $resourceId,
            'ip_address' => $request?->ip(),
            'user_agent' => $request?->userAgent(),
            'metadata' => $metadata,
            'created_at' => now(),
        ]);
    }
}
