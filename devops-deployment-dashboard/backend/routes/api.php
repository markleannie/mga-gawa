<?php

use App\Http\Controllers\ApplicationController;
use App\Http\Controllers\AuditLogController;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\ContainerController;
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\DeploymentController;
use App\Http\Controllers\HealthController;
use App\Http\Controllers\MetricsController;
use App\Http\Controllers\NotificationController;
use App\Http\Controllers\ProfileController;
use App\Http\Controllers\ReadinessController;
use App\Http\Controllers\ServerController;
use App\Http\Controllers\SettingsController;
use App\Http\Controllers\TwoFactorController;
use App\Http\Controllers\UserController;
use App\Http\Controllers\WebhookController;
use App\Http\Middleware\RequireTwoFactor;
use Illuminate\Support\Facades\Route;

// Unauthenticated readiness probe for orchestrators and deploy pipelines:
// verifies the database and cache/Redis, not just that PHP is running.
Route::get('/ready', ReadinessController::class);

Route::post('/webhooks/github', [WebhookController::class, 'github'])
    ->middleware('throttle:webhooks');

Route::middleware('throttle:auth')->group(function (): void {
    Route::post('/auth/login', [AuthController::class, 'login']);
});

Route::middleware(['auth:sanctum', RequireTwoFactor::class])->group(function (): void {
    Route::post('/auth/logout', [AuthController::class, 'logout']);
    Route::get('/auth/me', [AuthController::class, 'me']);

    Route::get('/dashboard', DashboardController::class);

    Route::get('/applications', [ApplicationController::class, 'index']);
    Route::post('/applications', [ApplicationController::class, 'store']);
    Route::get('/applications/{application}', [ApplicationController::class, 'show']);
    Route::put('/applications/{application}', [ApplicationController::class, 'update']);
    Route::delete('/applications/{application}', [ApplicationController::class, 'destroy']);
    Route::get('/applications/{application}/deployments', [ApplicationController::class, 'deployments']);
    Route::post('/applications/{application}/deploy', [ApplicationController::class, 'deploy'])
        ->middleware('throttle:deploy');
    Route::get('/applications/{application}/github', [ApplicationController::class, 'githubStatus']);

    Route::get('/deployments', [DeploymentController::class, 'index']);
    Route::get('/deployments/{deployment}', [DeploymentController::class, 'show']);
    Route::get('/deployments/{deployment}/logs', [DeploymentController::class, 'logs']);
    Route::post('/deployments/{deployment}/rollback', [DeploymentController::class, 'rollback'])
        ->middleware('throttle:deploy');

    Route::get('/servers', [ServerController::class, 'index']);
    Route::post('/servers', [ServerController::class, 'store']);
    Route::get('/servers/{server}', [ServerController::class, 'show']);
    Route::put('/servers/{server}', [ServerController::class, 'update']);
    Route::delete('/servers/{server}', [ServerController::class, 'destroy']);
    Route::get('/servers/{server}/metrics', [ServerController::class, 'metrics']);
    Route::post('/servers/refresh-metrics', [ServerController::class, 'refresh']);

    Route::get('/containers', [ContainerController::class, 'index']);
    Route::get('/containers/{container}', [ContainerController::class, 'show']);
    Route::post('/containers/{container}/restart', [ContainerController::class, 'restart'])
        ->middleware('throttle:containers');
    Route::post('/containers/{container}/start', [ContainerController::class, 'start'])
        ->middleware('throttle:containers');
    Route::post('/containers/{container}/stop', [ContainerController::class, 'stop'])
        ->middleware('throttle:containers');
    Route::get('/containers/{container}/logs', [ContainerController::class, 'logs'])
        ->middleware('throttle:containers');

    Route::get('/health', [HealthController::class, 'index']);
    Route::post('/applications/{application}/health-check', [HealthController::class, 'check'])
        ->middleware('throttle:health-check');

    Route::get('/metrics', MetricsController::class);
    Route::get('/audit-logs', [AuditLogController::class, 'index']);
    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::post('/notifications/{id}/read', [NotificationController::class, 'markRead']);
    Route::get('/settings', [SettingsController::class, 'show']);

    Route::get('/users', [UserController::class, 'index']);
    Route::post('/users', [UserController::class, 'store']);
    Route::put('/users/{user}', [UserController::class, 'update']);
    Route::delete('/users/{user}', [UserController::class, 'destroy']);

    // Self-service. /users above stays admin-only, so this is the only route a
    // non-admin can use to change their own password.
    Route::post('/profile/two-factor', [TwoFactorController::class, 'enable'])->middleware('throttle:containers');
    Route::post('/profile/two-factor/confirm', [TwoFactorController::class, 'confirm'])->middleware('throttle:containers');
    Route::delete('/profile/two-factor', [TwoFactorController::class, 'disable'])->middleware('throttle:containers');
    Route::post('/profile/two-factor/recovery-codes', [TwoFactorController::class, 'regenerate'])->middleware('throttle:containers');

    Route::get('/profile', [ProfileController::class, 'show']);
    Route::put('/profile/password', [ProfileController::class, 'updatePassword']);
});
