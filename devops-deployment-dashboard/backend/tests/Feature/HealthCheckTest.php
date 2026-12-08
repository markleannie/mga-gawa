<?php

namespace Tests\Feature;

use App\Enums\HealthStatus;
use App\Enums\RoleName;
use App\Notifications\PlatformEventNotification;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Notification;
use Tests\TestCase;

class HealthCheckTest extends TestCase
{
    public function test_records_healthy_response(): void
    {
        $this->fakeHttp(['https://example.test/health' => Http::response('ok', 200)]);
        $admin = $this->user();
        $application = $this->applicationFor($admin);

        $this->actingAs($admin)->postJson('/api/applications/'.$application->id.'/health-check')
            ->assertOk()
            ->assertJsonPath('data.status', HealthStatus::Healthy->value);
    }

    public function test_records_unhealthy_response(): void
    {
        $this->fakeHttp(['https://example.test/health' => Http::response('no', 500)]);
        $admin = $this->user();
        $application = $this->applicationFor($admin);

        $this->actingAs($admin)->postJson('/api/applications/'.$application->id.'/health-check')
            ->assertOk()
            ->assertJsonPath('data.status', HealthStatus::Unhealthy->value);
    }

    public function test_index_returns_null_for_applications_without_a_server(): void
    {
        $admin = $this->user();
        $this->applicationFor($admin);

        $this->actingAs($admin)->getJson('/api/health')
            ->assertOk()
            ->assertJsonPath('data.0.application.server', null)
            ->assertJsonPath('data.0.application.latest_deployment', null);
    }

    public function test_repeated_unhealthy_checks_do_not_resend_alerts(): void
    {
        Notification::fake();

        $this->fakeHttp(['https://example.test/health' => Http::response('no', 500)]);
        $admin = $this->user();
        $application = $this->applicationFor($admin);

        $this->actingAs($admin)->postJson('/api/applications/'.$application->id.'/health-check')->assertOk();
        Notification::assertSentTimes(PlatformEventNotification::class, 1);

        $this->actingAs($admin)->postJson('/api/applications/'.$application->id.'/health-check')->assertOk();
        Notification::assertSentTimes(PlatformEventNotification::class, 1);
    }

    public function test_recovery_clears_the_alert_cooldown(): void
    {
        Notification::fake();

        $this->fakeHttp([
            'https://example.test/health' => Http::sequence()
                ->push('no', 500)
                ->push('ok', 200)
                ->push('no', 500),
        ]);
        $admin = $this->user();
        $application = $this->applicationFor($admin);

        $this->actingAs($admin)->postJson('/api/applications/'.$application->id.'/health-check')->assertOk();
        $this->actingAs($admin)->postJson('/api/applications/'.$application->id.'/health-check')->assertOk();
        $this->actingAs($admin)->postJson('/api/applications/'.$application->id.'/health-check')->assertOk();

        Notification::assertSentTimes(PlatformEventNotification::class, 2);
    }

    public function test_health_index_is_scoped_for_developers(): void
    {
        $admin = $this->user();
        $developer = $this->user(RoleName::Developer);
        $mine = $this->applicationFor($admin, overrides: ['name' => 'Mine']);
        $mine->assignedUsers()->attach($developer->id);
        $this->applicationFor($admin, overrides: ['name' => 'Theirs']);

        $response = $this->actingAs($developer)->getJson('/api/health')->assertOk();
        $names = collect($response->json('data'))->pluck('application.name');

        $this->assertSame(['Mine'], $names->all());
    }
}
