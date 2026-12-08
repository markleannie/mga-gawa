<?php

namespace App\Notifications\Channels;

use App\Notifications\PlatformEventNotification;
use Illuminate\Notifications\Notification;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Throwable;

/**
 * Posts to a Slack-compatible incoming webhook (Slack, Mattermost, and most
 * chat servers accept the same JSON). Deliberately dependency-free: the app
 * must not grow a vendor SDK for one HTTP POST.
 */
class SlackWebhookChannel
{
    public function send(object $notifiable, Notification $notification): void
    {
        $url = config('devops.slack_webhook_url');

        if (! $notification instanceof PlatformEventNotification || ! is_string($url) || $url === '') {
            return;
        }

        try {
            Http::timeout(5)
                ->withHeaders(['Content-Type' => 'application/json'])
                ->post($url, $notification->toSlack($notifiable))
                ->throw();
        } catch (Throwable $e) {
            // An unreachable webhook must not fail the queued notification job
            // and fill failed_jobs with retries of an already-delivered page.
            Log::warning('Slack webhook delivery failed.', [
                'event' => $notification->event ?? null,
                'error' => $e->getMessage(),
            ]);
        }
    }
}
