<?php

namespace App\Notifications;

use App\Models\Application;
use App\Models\Deployment;
use App\Notifications\Channels\SlackWebhookChannel;
use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Notifications\Messages\MailMessage;
use Illuminate\Notifications\Notification;

class PlatformEventNotification extends Notification implements ShouldQueue
{
    use Queueable;

    public function __construct(
        public string $event,
        public string $title,
        public string $body,
        public array $context = [],
    ) {}

    /**
     * Friendly names come from NOTIFICATION_CHANNELS, so they have to be
     * resolved to the channel Laravel actually dispatches to. Names that are not
     * in the map are dropped: an unrecognised channel makes the notification
     * sender throw, and this runs inside the deployment job that raised the
     * event.
     *
     * @return array<int, string>
     */
    public function via(object $notifiable): array
    {
        $channels = [
            'database' => 'database',
            'mail' => 'mail',
            'slack' => SlackWebhookChannel::class,
        ];

        $via = [];

        foreach ((array) config('devops.notification_channels', ['database']) as $channel) {
            $resolved = $channels[$channel] ?? null;

            if ($resolved !== null && ! in_array($resolved, $via, true)) {
                $via[] = $resolved;
            }
        }

        return $via;
    }

    public function toMail(object $notifiable): MailMessage
    {
        $message = (new MailMessage)
            ->subject($this->title)
            ->line($this->body);

        if ($link = $this->link()) {
            $message->action($link['label'], $link['url']);
        }

        return $message;
    }

    /**
     * Incoming-webhook payload. `text` stays plain because Slack shows it as the
     * fallback in notifications and on clients that cannot render attachments.
     *
     * @return array<string, mixed>
     */
    public function toSlack(object $notifiable): array
    {
        $text = $this->body;

        if ($link = $this->link()) {
            $text .= sprintf("\n<%s|%s>", $link['url'], $link['label']);
        }

        return [
            'text' => $this->title,
            'attachments' => [[
                'color' => str_contains($this->event, 'failed') || str_contains($this->event, 'unhealthy')
                    ? 'danger'
                    : 'good',
                'title' => $this->title,
                'text' => $text,
                'footer' => config('app.name'),
            ]],
        ];
    }

    /**
     * @return array{label: string, url: string}|null
     */
    private function link(): ?array
    {
        $base = rtrim((string) config('devops.frontend_url'), '/');

        if (isset($this->context['deployment_id'])) {
            return [
                'label' => 'Open deployment',
                'url' => $base.'/deployments/'.$this->context['deployment_id'],
            ];
        }

        if (isset($this->context['application_id'])) {
            return [
                'label' => 'Open application',
                'url' => $base.'/applications/'.$this->context['application_id'],
            ];
        }

        return null;
    }

    public function toArray(object $notifiable): array
    {
        return [
            'event' => $this->event,
            'title' => $this->title,
            'body' => $this->body,
            'context' => $this->context,
        ];
    }

    public static function deploymentFinished(Deployment $deployment): self
    {
        $ok = $deployment->status->value === 'success';

        return new self(
            $ok ? 'deployment.success' : 'deployment.failed',
            $ok ? 'Deployment successful' : 'Deployment failed',
            sprintf('%s %s', $deployment->application->name, $ok ? 'deployed successfully.' : 'failed to deploy.'),
            ['deployment_id' => $deployment->id, 'application_id' => $deployment->application_id],
        );
    }

    public static function applicationUnhealthy(Application $application, string $reason): self
    {
        return new self(
            'application.unhealthy',
            'Application unhealthy',
            $application->name.': '.$reason,
            ['application_id' => $application->id],
        );
    }

    public static function rollbackCompleted(Deployment $deployment): self
    {
        return new self(
            'rollback.completed',
            'Rollback completed',
            $deployment->application->name.' was rolled back.',
            ['deployment_id' => $deployment->id],
        );
    }

    public static function containerStopped(Application $application, string $container): self
    {
        return new self(
            'container.stopped',
            'Container stopped',
            $application->name.' container '.$container.' was stopped.',
            ['application_id' => $application->id, 'container' => $container],
        );
    }
}
