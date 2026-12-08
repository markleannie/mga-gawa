<?php

namespace App\Services;

use App\Models\Application;
use App\Models\User;
use App\Notifications\PlatformEventNotification;
use Illuminate\Contracts\Notifications\Dispatcher;

class NotificationDispatcher
{
    public function __construct(private Dispatcher $dispatcher) {}

    public function notifyOperators(PlatformEventNotification $notification): void
    {
        User::query()->whereHas('role', function ($q) {
            $q->whereIn('name', ['admin', 'developer']);
        })->each(function (User $user) use ($notification) {
            $this->dispatcher->send($user, $notification);
        });
    }

    public function notifyApplication(Application $application, PlatformEventNotification $notification): void
    {
        $users = $application->assignedUsers()->with('role')->get();
        $admins = User::query()->whereHas('role', fn ($q) => $q->where('name', 'admin'))->get();
        $admins->merge($users)->unique('id')->each(function (User $user) use ($notification) {
            $this->dispatcher->send($user, $notification);
        });
    }
}
