<?php

use App\Jobs\PollHealthChecksJob;
use App\Jobs\RefreshServerMetricsJob;
use App\Jobs\SyncServerContainersJob;
use App\Models\AuditLog;
use App\Models\DeploymentLog;
use App\Models\HealthCheck;
use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Schedule;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

Schedule::command('deployments:reconcile')->everyMinute()->withoutOverlapping()->onOneServer();

Schedule::job(new PollHealthChecksJob)
    ->everyMinute()
    ->withoutOverlapping(5)
    ->onOneServer()
    ->onFailure(function ($e): void {
        Log::error('schedule.poll_health_checks_failed', ['error' => $e->getMessage()]);
    });

Schedule::job(new SyncServerContainersJob)
    ->everyFiveMinutes()
    ->withoutOverlapping(15)
    ->onOneServer()
    ->onFailure(function ($e): void {
        Log::error('schedule.sync_containers_failed', ['error' => $e->getMessage()]);
    });

Schedule::job(new RefreshServerMetricsJob)
    ->everyFiveMinutes()
    ->withoutOverlapping(15)
    ->onOneServer()
    ->onFailure(function ($e): void {
        Log::error('schedule.refresh_metrics_failed', ['error' => $e->getMessage()]);
    });

// Health polling writes a row per application per interval; without pruning these
// tables grow without bound.
Schedule::command('model:prune', [
    '--model' => [HealthCheck::class, DeploymentLog::class, AuditLog::class],
])->daily()->onOneServer();
