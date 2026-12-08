<?php

namespace App\Providers;

use App\Models\Application;
use App\Models\AuditLog;
use App\Models\ContainerRecord;
use App\Models\Deployment;
use App\Models\Server;
use App\Models\User;
use App\Policies\ApplicationPolicy;
use App\Policies\AuditLogPolicy;
use App\Policies\ContainerRecordPolicy;
use App\Policies\DeploymentPolicy;
use App\Policies\ServerPolicy;
use App\Policies\UserPolicy;
use App\Services\Drivers\FakeServerDriver;
use App\Services\Drivers\ServerDriverFactory;
use App\Services\Drivers\ServerDriverInterface;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;
use Illuminate\Support\Str;
use Laravel\Fortify\Fortify;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        Fortify::ignoreRoutes();
        $this->app->singleton(ServerDriverFactory::class);
        $this->app->singleton(FakeServerDriver::class);
        $this->app->bind(ServerDriverInterface::class, function ($app) {
            return $app->make(ServerDriverFactory::class)->default();
        });
    }

    public function boot(): void
    {
        JsonResource::withoutWrapping();

        Gate::policy(Application::class, ApplicationPolicy::class);
        Gate::policy(Server::class, ServerPolicy::class);
        Gate::policy(Deployment::class, DeploymentPolicy::class);
        Gate::policy(User::class, UserPolicy::class);
        Gate::policy(AuditLog::class, AuditLogPolicy::class);
        Gate::policy(ContainerRecord::class, ContainerRecordPolicy::class);

        RateLimiter::for('auth', function (Request $request) {
            // Keyed on the submitted address as well as the resolved IP. nginx
            // rewrites X-Forwarded-For to its own $remote_addr, so every user
            // behind the single published port shares one bucket and a busy team
            // would otherwise lock each other out of signing in.
            $email = Str::lower(trim((string) $request->input('email')));

            return Limit::perMinute(10)->by($email.'|'.$request->ip());
        });

        RateLimiter::for('deploy', function (Request $request) {
            return Limit::perMinute(20)->by(optional($request->user())->id ?: $request->ip());
        });

        RateLimiter::for('webhooks', function (Request $request) {
            return Limit::perMinute(60)->by($request->ip());
        });

        RateLimiter::for('containers', function (Request $request) {
            return Limit::perMinute(30)->by(optional($request->user())->id ?: $request->ip());
        });

        RateLimiter::for('health-check', function (Request $request) {
            return Limit::perMinute(10)->by(optional($request->user())->id ?: $request->ip());
        });
    }
}
