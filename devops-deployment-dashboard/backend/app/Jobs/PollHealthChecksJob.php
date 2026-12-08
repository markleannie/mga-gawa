<?php

namespace App\Jobs;

use App\Models\Application;
use App\Services\HealthCheckService;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;
use Illuminate\Support\Facades\Log;

class PollHealthChecksJob implements ShouldQueue
{
    use Queueable;

    public int $timeout = 1700;

    /** The scheduler ticks every minute; each application honours its own interval. */
    public function handle(HealthCheckService $health): void
    {
        Application::query()
            ->whereNotNull('health_check_url')
            ->with('latestHealthCheck')
            ->chunkById(50, function ($applications) use ($health): void {
                foreach ($applications as $application) {
                    $interval = max(15, (int) ($application->health_check_interval ?: 60));
                    $lastCheckedAt = $application->latestHealthCheck?->checked_at;

                    if ($lastCheckedAt !== null && $lastCheckedAt->gt(now()->subSeconds($interval))) {
                        continue;
                    }

                    try {
                        $health->check($application);
                    } catch (\Throwable $e) {
                        // One unreachable application must not abort the sweep.
                        Log::warning('health_check.poll_failed', [
                            'application_id' => $application->id,
                            'error' => $e->getMessage(),
                        ]);
                    }
                }
            });
    }
}
