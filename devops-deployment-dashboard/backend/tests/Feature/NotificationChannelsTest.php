<?php

namespace Tests\Feature;

use App\Enums\DeploymentStatus;
use App\Models\Deployment;
use App\Models\User;
use App\Notifications\Channels\SlackWebhookChannel;
use App\Notifications\PlatformEventNotification;
use App\Services\NotificationDispatcher;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Notification;
use Tests\TestCase;

class NotificationChannelsTest extends TestCase
{
    public function test_only_the_database_channel_is_used_by_default(): void
    {
        Notification::fake();
        $admin = $this->user();

        app(NotificationDispatcher::class)->notifyOperators(
            PlatformEventNotification::deploymentFinished($this->failedDeployment())
        );

        Notification::assertSentTo($admin, PlatformEventNotification::class, function ($notification, array $channels) {
            return $channels === ['database'];
        });
    }

    public function test_a_delivered_event_is_persisted_for_the_in_app_inbox(): void
    {
        $admin = $this->user();

        app(NotificationDispatcher::class)->notifyOperators(
            PlatformEventNotification::deploymentFinished($this->failedDeployment())
        );

        $this->assertDatabaseHas('notifications', [
            'type' => PlatformEventNotification::class,
            'notifiable_type' => User::class,
            'notifiable_id' => $admin->id,
        ]);

        $payload = $admin->notifications()->firstOrFail()->data;
        $this->assertSame('deployment.failed', $payload['event']);
        $this->assertSame('Deployment failed', $payload['title']);
    }

    public function test_configured_channels_are_used(): void
    {
        Config::set('devops.notification_channels', ['database', 'mail', 'slack']);
        $notification = PlatformEventNotification::deploymentFinished($this->failedDeployment());

        $this->assertSame(
            ['database', 'mail', SlackWebhookChannel::class],
            $notification->via($this->user()),
        );
    }

    public function test_channels_are_not_delivered_twice_when_repeated(): void
    {
        Config::set('devops.notification_channels', ['slack', 'database', 'slack']);

        $this->assertSame(
            [SlackWebhookChannel::class, 'database'],
            PlatformEventNotification::applicationUnhealthy(
                $this->applicationFor($this->user()),
                'connection refused'
            )->via($this->user()),
        );
    }

    public function test_slack_name_from_the_environment_delivers_to_the_webhook(): void
    {
        $this->fakeHttp(['https://hooks.example.test/*' => Http::response('ok', 200)]);
        Config::set('devops.notification_channels', ['slack']);
        Config::set('devops.slack_webhook_url', 'https://hooks.example.test/services/T/B/X');

        $this->user()->notifyNow(PlatformEventNotification::applicationUnhealthy(
            $this->applicationFor($this->user()),
            'timed out'
        ));

        Http::assertSentCount(1);
    }

    public function test_unknown_channels_are_dropped(): void
    {
        Config::set('devops.notification_channels', ['database', 'telegram', 'MAIL']);

        $this->assertSame(['database'], PlatformEventNotification::applicationUnhealthy(
            $this->applicationFor($this->user()),
            'connection refused'
        )->via($this->user()));
    }

    public function test_mail_carries_the_event_and_a_link_into_the_dashboard(): void
    {
        Config::set('devops.frontend_url', 'https://ops.example.com/');
        $notification = PlatformEventNotification::deploymentFinished($this->failedDeployment(id: 7));
        $message = $notification->toMail($this->user());

        $this->assertSame('Deployment failed', $message->subject);
        $this->assertSame('api failed to deploy.', $message->introLines[0]);
        $this->assertSame('Open deployment', $message->actionText);
        $this->assertSame('https://ops.example.com/deployments/7', $message->actionUrl);
    }

    public function test_slack_payload_marks_failures_and_links_the_deployment(): void
    {
        Config::set('devops.frontend_url', 'https://ops.example.com');

        $failed = PlatformEventNotification::deploymentFinished($this->failedDeployment(id: 7))
            ->toSlack($this->user());

        $succeeded = PlatformEventNotification::deploymentFinished($this->successfulDeployment())
            ->toSlack($this->user());

        $this->assertSame('Deployment failed', $failed['text']);
        $this->assertSame('danger', $failed['attachments'][0]['color']);
        $this->assertStringContainsString(
            '<https://ops.example.com/deployments/7|Open deployment>',
            $failed['attachments'][0]['text'],
        );
        $this->assertSame('good', $succeeded['attachments'][0]['color']);
    }

    public function test_slack_channel_posts_to_the_configured_webhook(): void
    {
        $this->fakeHttp(['https://hooks.example.test/*' => Http::response('ok', 200)]);
        Config::set('devops.slack_webhook_url', 'https://hooks.example.test/services/T/B/X');

        (new SlackWebhookChannel)->send(
            $this->user(),
            PlatformEventNotification::applicationUnhealthy($this->applicationFor($this->user()), 'timed out')
        );

        Http::assertSent(function ($request) {
            $body = $request->data();

            return $request->url() === 'https://hooks.example.test/services/T/B/X'
                && $body['text'] === 'Application unhealthy'
                && str_contains($body['attachments'][0]['text'], 'timed out');
        });
    }

    public function test_slack_channel_without_a_webhook_url_sends_nothing(): void
    {
        Http::fake();
        Config::set('devops.slack_webhook_url', null);

        (new SlackWebhookChannel)->send(
            $this->user(),
            PlatformEventNotification::applicationUnhealthy($this->applicationFor($this->user()), 'timed out')
        );

        Http::assertNothingSent();
    }

    public function test_a_rejecting_webhook_does_not_throw(): void
    {
        Log::spy();
        $this->fakeHttp(['https://hooks.example.test/*' => Http::response('invalid_payload', 400)]);
        Config::set('devops.slack_webhook_url', 'https://hooks.example.test/services/T/B/X');

        (new SlackWebhookChannel)->send(
            $this->user(),
            PlatformEventNotification::applicationUnhealthy($this->applicationFor($this->user()), 'timed out')
        );

        // A chat outage must not push an already-delivered event into failed_jobs.
        Log::shouldHaveReceived('warning')->once();
    }

    public function test_settings_report_the_channels_but_never_the_webhook_url(): void
    {
        Config::set('devops.slack_webhook_url', 'https://hooks.example.test/services/T/B/secret-token');

        $response = $this->actingAs($this->user())->getJson('/api/settings')->assertOk();

        $response->assertJsonPath('data.notification_channels', ['database']);
        $this->assertStringNotContainsString('secret-token', $response->getContent());
    }

    private function failedDeployment(?int $id = null): Deployment
    {
        $deployment = $this->deploymentWithStatus(DeploymentStatus::Failed);
        $deployment->id = $id ?? 1;

        return $deployment;
    }

    private function successfulDeployment(): Deployment
    {
        return $this->deploymentWithStatus(DeploymentStatus::Success);
    }

    private function deploymentWithStatus(DeploymentStatus $status): Deployment
    {
        $application = $this->applicationFor($this->user(), overrides: ['name' => 'api']);
        $deployment = new Deployment;
        $deployment->status = $status;
        $deployment->setRelation('application', $application);

        return $deployment;
    }
}
