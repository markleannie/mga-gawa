<?php

namespace App\Jobs;

use App\Notifications\RecoveryToken;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;
use Illuminate\Support\Facades\Password;

class SendRecoveryInstructions implements ShouldQueue
{
    use Queueable;

    public int $tries = 3;

    // Retry after the broker's resend throttle, so a transport error can retry.
    public array $backoff = [65, 130, 260];

    public function __construct(public string $email) {}

    public function handle(): void
    {
        Password::sendResetLink(['email' => $this->email], fn ($user, $token) => $user->notify(new RecoveryToken($token)));
    }
}
