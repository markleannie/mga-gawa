<?php

namespace App\Services;

use App\Enums\ApplicationStatus;
use App\Enums\HealthStatus;
use App\Models\Application;
use App\Models\HealthCheck;
use App\Notifications\PlatformEventNotification;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class HealthCheckService
{
    private const ALERT_COOLDOWN_MINUTES = 30;

    public function __construct(private NotificationDispatcher $notifications) {}

    public function waitUntilReady(Application $application): HealthCheck
    {
        $deadline = microtime(true) + max(0, (int) config('devops.readiness_window_seconds', 60));
        do {
            $check = $this->check($application, false);
            if ($check->status === HealthStatus::Healthy || microtime(true) >= $deadline) {
                $this->dispatchAlert($application, $check);

                return $check;
            }
            usleep((int) (min(max(1, (int) config('devops.readiness_interval_seconds', 2)), max(0, $deadline - microtime(true))) * 1000000));
        } while (true);
    }

    public function check(Application $application, bool $alert = true): HealthCheck
    {
        if (blank($application->health_check_url)) {
            return $application->healthChecks()->create([
                'status' => HealthStatus::Unknown,
                'http_status' => null,
                'latency_ms' => null,
                'failure_reason' => 'No health check URL configured',
                'checked_at' => now(),
            ]);
        }

        $method = strtoupper($application->health_check_method ?: 'GET');
        if (! in_array($method, ['GET', 'HEAD'], true)) {
            $method = 'GET';
        }

        $started = microtime(true);
        try {
            $response = Http::timeout(max(1, (int) ($application->health_check_timeout ?: 10)))
                ->withHeaders(['Accept' => 'application/json'])
                ->send($method, $application->health_check_url);

            $latency = (int) round((microtime(true) - $started) * 1000);
            $ok = $response->successful();
            $check = $application->healthChecks()->create([
                'status' => $ok ? HealthStatus::Healthy : HealthStatus::Unhealthy,
                'http_status' => $response->status(),
                'latency_ms' => $latency,
                'failure_reason' => $ok ? null : 'Unexpected HTTP status',
                'checked_at' => now(),
            ]);
        } catch (\Throwable $e) {
            Log::warning('health_check.failed', [
                'application_id' => $application->id,
                'error' => $e->getMessage(),
            ]);
            $latency = (int) round((microtime(true) - $started) * 1000);
            $check = $application->healthChecks()->create([
                'status' => HealthStatus::Unhealthy,
                'http_status' => null,
                'latency_ms' => $latency,
                'failure_reason' => 'Health check request failed',
                'checked_at' => now(),
            ]);
        }

        $application->update([
            'status' => $check->status === HealthStatus::Healthy
                ? ApplicationStatus::Online
                : ApplicationStatus::Offline,
        ]);

        if ($alert) {
            $this->dispatchAlert($application, $check);
        }

        return $check;
    }

    private function dispatchAlert(Application $application, HealthCheck $check): void
    {
        $key = 'health_alert:'.$application->id;

        if ($check->status !== HealthStatus::Unhealthy) {
            Cache::forget($key);

            return;
        }

        if (Cache::has($key)) {
            return;
        }

        Cache::put($key, true, now()->addMinutes(self::ALERT_COOLDOWN_MINUTES));
        $this->notifications->notifyApplication(
            $application,
            PlatformEventNotification::applicationUnhealthy($application, (string) $check->failure_reason),
        );
    }
}
