<?php

return [
    'readiness_window_seconds' => (int) env('READINESS_WINDOW_SECONDS', 60),
    'readiness_interval_seconds' => (int) env('READINESS_INTERVAL_SECONDS', 2),
    'queued_expiry_seconds' => (int) env('QUEUED_EXPIRY_SECONDS', 3600),
    'running_expiry_seconds' => (int) env('RUNNING_EXPIRY_SECONDS', 2100),
    'require_privileged_mfa' => (bool) env('REQUIRE_PRIVILEGED_MFA', false),
    'deploy_root' => env('DEPLOY_ROOT', '/opt/apps'),
    'server_driver' => env('SERVER_DRIVER', 'ssh'),
    'docker_socket' => env('DOCKER_SOCKET', '/var/run/docker.sock'),
    'github_webhook_max_age' => (int) env('GITHUB_WEBHOOK_MAX_AGE', 300),
    'frontend_url' => env('FRONTEND_URL', 'http://localhost:8080'),
    // A deployment that replaces the running container and then fails its
    // readiness check leaves production on the broken version, so the runner
    // restores the last known good image on its own.
    'auto_rollback_on_failure' => (bool) env('AUTO_ROLLBACK_ON_FAILURE', true),
    // How long a deployment may sit in `queued` before the dashboard assumes no
    // worker is draining the queue. A healthy worker picks a job up in seconds.
    'queue_stall_seconds' => (int) env('QUEUE_STALL_SECONDS', 300),
    // Off by default: an uncompromised() check calls the HIBP API on every
    // account write, which a self-hosted or air-gapped install cannot make.
    'check_leaked_passwords' => (bool) env('CHECK_LEAKED_PASSWORDS', false),
    // Where platform events (deploy finished, application unhealthy, container
    // stopped, rollback) are delivered. 'database' backs the in-app inbox and is
    // the only channel on by default; 'mail' and 'slack' are opt-in because a
    // self-hosted install often has neither a mail transport nor a webhook URL.
    // Unknown names are ignored, so a typo cannot break the deployment job that
    // raised the event.
    'notification_channels' => array_values(array_filter(array_map(
        'trim',
        explode(',', (string) env('NOTIFICATION_CHANNELS', 'database')),
    ))),
    'slack_webhook_url' => env('SLACK_WEBHOOK_URL'),
];
