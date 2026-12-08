<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;

class SettingsController extends Controller
{
    public function show(Request $request)
    {
        abort_unless($request->user()->isAdmin(), 403);

        return $this->ok([
            'app_name' => config('app.name'),
            'deploy_root' => config('devops.deploy_root'),
            'server_driver' => config('devops.server_driver'),
            'frontend_url' => config('devops.frontend_url'),
            // Channel names only. SLACK_WEBHOOK_URL is a shared secret that
            // anyone who can post to the chat can rotate, so it never leaves the
            // server even for an admin.
            'notification_channels' => config('devops.notification_channels'),
        ]);
    }
}
