<?php

namespace App\Notifications;

use Illuminate\Notifications\Messages\MailMessage;
use Illuminate\Notifications\Notification;

class RecoveryToken extends Notification
{
    public function __construct(private string $token) {}

    public function via(object $notifiable): array
    {
        return ['mail'];
    }

    public function toMail(object $notifiable): MailMessage
    {
        return (new MailMessage)->subject('PortfolioPH password recovery')->line('Enter this recovery token in PortfolioPH:')->line($this->token)->line('This single-use token expires in 60 minutes. If you did not request this, ignore this email.');
    }
}
