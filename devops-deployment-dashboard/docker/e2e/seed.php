<?php

require '/var/www/html/vendor/autoload.php';
$app = require '/var/www/html/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();
$user = App\Models\User::query()->create([
    'name' => 'Smoke Admin', 'email' => 'smoke@example.test', 'password' => 'SmokeTestPass!2026',
    'role_id' => App\Models\Role::query()->where('name', 'admin')->value('id'),
]);
$server = App\Models\Server::query()->create([
    'name' => 'Smoke Server', 'host' => '127.0.0.1', 'ssh_port' => 22, 'ssh_user' => 'deploy', 'driver' => 'fake',
]);
App\Models\Application::query()->create([
    'name' => 'Smoke App', 'branch' => 'main', 'environment' => 'staging', 'docker_container' => 'smoke-app',
    'deployment_path' => '/opt/apps/smoke', 'server_id' => $server->id, 'created_by' => $user->id,
]);

$mfa = App\Models\User::query()->create([
    'name' => 'MFA Admin', 'email' => 'mfa@example.test', 'password' => 'SmokeTestPass!2026',
    'role_id' => $user->role_id,
]);
$mfa->forceFill([
    'two_factor_secret' => Laravel\Fortify\Fortify::currentEncrypter()->encrypt('JBSWY3DPEHPK3PXP'),
    'two_factor_recovery_codes' => Laravel\Fortify\Fortify::currentEncrypter()->encrypt(json_encode(['smoke-recovery-code'])),
    'two_factor_confirmed_at' => now(),
])->save();
