<?php

use App\Http\Controllers\Api\V1\AcademicController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\JobController;
use App\Http\Controllers\Api\V1\PortfolioController;
use App\Http\Controllers\Api\V1\ProjectController;
use App\Http\Controllers\Api\V1\SyncController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    Route::middleware('throttle:authentication')->group(function () {
        Route::post('/auth/login', [AuthController::class, 'login']);
        Route::post('/auth/register', [AuthController::class, 'register']);
    });
    Route::middleware('throttle:recovery')->group(function () {
        Route::post('/auth/forgot-password', [AuthController::class, 'forgotPassword']);
        Route::post('/auth/reset-password', [AuthController::class, 'resetPassword']);
    });
    Route::middleware(['auth:sanctum', 'active'])->group(function () {
        Route::get('/users/me', fn (Request $r) => response()->json(['data' => $r->user()]));
        Route::post('/auth/logout', [AuthController::class, 'logout']);
        Route::post('/auth/password', [AuthController::class, 'changePassword'])->middleware('throttle:recovery');
        Route::get('/jobs', [JobController::class, 'index']);
        Route::post('/jobs/{job}/apply', [JobController::class, 'apply'])->middleware('throttle:30,1');
        Route::get('/applications', [JobController::class, 'applications']);
        Route::get('/academic/progress', [AcademicController::class, 'index']);
        Route::get('/sync', [SyncController::class, 'pull']);
        Route::post('/sync', [SyncController::class, 'push'])->middleware('throttle:120,1');
        Route::get('/portfolios', [PortfolioController::class, 'index']);
        Route::post('/portfolios', [PortfolioController::class, 'store']);
        Route::get('/portfolios/{portfolio}', [PortfolioController::class, 'show']);
        Route::put('/portfolios/{portfolio}', [PortfolioController::class, 'update']);
        Route::delete('/portfolios/{portfolio}', [PortfolioController::class, 'destroy']);
        Route::post('/portfolios/{id}/restore', [PortfolioController::class, 'restore']);
        Route::get('/portfolios/{portfolio}/projects', [ProjectController::class, 'index']);
        Route::get('/portfolios/{portfolio}/projects/{project}', [ProjectController::class, 'show']);
        Route::post('/portfolios/{portfolio}/projects', [ProjectController::class, 'write']);
        Route::put('/portfolios/{portfolio}/projects/{project}', [ProjectController::class, 'write']);
        Route::delete('/portfolios/{portfolio}/projects/{project}', [ProjectController::class, 'write']);
    });
});
