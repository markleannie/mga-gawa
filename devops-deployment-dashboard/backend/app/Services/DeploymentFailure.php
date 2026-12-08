<?php

namespace App\Services;

use App\Enums\DeploymentStatus;
use App\Models\Deployment;
use App\Models\DeploymentLog;
use Closure;
use Illuminate\Support\Facades\DB;

class DeploymentFailure
{
    public function mark(int $id, string $reason, ?Closure $condition = null): bool
    {
        return DB::transaction(function () use ($id, $reason, $condition): bool {
            $deployment = Deployment::query()->lockForUpdate()->find($id);
            if (! $deployment || ! in_array($deployment->status, [DeploymentStatus::Queued, DeploymentStatus::Running], true)) {
                return false;
            }
            if ($condition && ! $condition($deployment)) {
                return false;
            }
            $deployment->update([
                'status' => DeploymentStatus::Failed,
                'error_message' => $reason,
                'finished_at' => now(),
                'duration' => $deployment->elapsedSeconds(),
            ]);
            DeploymentLog::query()->create([
                'deployment_id' => $id,
                'level' => 'error',
                'message' => $reason,
                'logged_at' => now(),
            ]);

            return true;
        });
    }
}
