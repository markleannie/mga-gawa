<?php

use App\Enums\DeploymentStatus;
use App\Jobs\RunDeploymentJob;
use App\Models\Application;
use App\Models\Deployment;
use App\Models\Role;
use App\Models\Server;
use App\Models\User;
use App\Services\DeploymentService;
use App\Services\Drivers\RemoteSshDriver;
use App\Services\RollbackService;
use Illuminate\Contracts\Console\Kernel;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Queue;
use Illuminate\Support\Facades\Redis;
use Illuminate\Validation\ValidationException;

require __DIR__.'/../vendor/autoload.php';
$app = require __DIR__.'/../bootstrap/app.php';
$app->make(Kernel::class)->bootstrap();

function check(bool $condition, string $message): void
{
    if (! $condition) {
        throw new RuntimeException($message);
    }
    echo "PASS: {$message}\n";
}

if (($argv[1] ?? '') === 'persistence') {
    check(Redis::get('integration:persist') === 'survived', 'Redis data survives container recreation');
    check(Queue::size() === 1, 'Queued deployment survives Redis recreation');
    exit;
}

if (($argv[1] ?? '') === 'completed') {
    $first = Deployment::query()->firstOrFail();
    check($first->status === DeploymentStatus::Success && $first->duration >= 0, 'Redis worker completes SSH deployment with an unsigned MySQL duration');
    config(['queue.default' => 'sync']);
    $second = app(DeploymentService::class)->queue($first->application, $first->triggerer, 'manual', trim(file_get_contents('/fixture/first-sha')));
    check($second->status === DeploymentStatus::Success && $second->duration >= 0, 'Second exact-commit deployment persists successfully in MySQL');
    $rollback = app(RollbackService::class)->queue($second, $first->triggerer);
    check($rollback->status === DeploymentStatus::RolledBack && $rollback->duration >= 0, 'Rollback records an unsigned MySQL duration');
    check($first->application->fresh()->docker_image === $first->image_tag, 'Rollback restores the previous deployment image');
    $abandoned = Deployment::query()->create([
        'application_id' => $first->application_id, 'branch' => 'main',
        'status' => DeploymentStatus::Running, 'started_at' => now()->subSeconds(2),
    ]);
    (new RunDeploymentJob($abandoned->id))->failed(new RuntimeException('fixture timeout'));
    check($abandoned->fresh()->status === DeploymentStatus::Failed && $abandoned->fresh()->duration >= 0, 'Worker failure persists terminal status and unsigned duration in MySQL');
    exit;
}

$user = User::factory()->create(['role_id' => Role::query()->where('name', 'admin')->value('id')]);
$server = Server::query()->create([
    'name' => 'Integration SSH', 'host' => 'ssh', 'ssh_port' => 22, 'ssh_user' => 'root', 'driver' => 'ssh',
    'ssh_private_key' => file_get_contents('/fixture/test_key'),
    'host_fingerprint' => hash('sha256', implode(' ', array_slice(explode(' ', trim(file_get_contents('/fixture/host_key.pub'))), 0, 2))),
]);
$application = Application::factory()->create([
    'server_id' => $server->id, 'created_by' => $user->id, 'branch' => 'main',
    'deployment_path' => '/opt/apps/test-app', 'docker_container' => 'test-app', 'test_command' => null, 'health_check_url' => null,
]);
$driver = app(RemoteSshDriver::class);
$sha = trim(file_get_contents('/fixture/first-sha'));
$git = $driver->fetchGit($server, $application, 'main', $sha);
check($git['sha'] === $sha && $git['message'] === 'first', 'SSH checks out exact queued commit after branch advances');
$driver->composeUp($server, $application, 'integration-app:first');
check($driver->dockerStatus($server)['running'], 'Remote Docker daemon responds');
$driver->fetchGit($server, $application, 'main');
$driver->composeUp($server, $application, 'integration-app:second');
$driver->restoreImage($server, $application, 'integration-app:first');
$containers = $driver->listContainers($server);
check(count($containers) === 1 && $containers[0]['image'] === 'integration-app:first', 'SSH Compose rollback restores prior built image');
$server->host_fingerprint = str_repeat('0', 64);
try {
    $driver->fetchGit($server, $application, 'main');
    throw new RuntimeException('Mismatched host key was accepted');
} catch (RuntimeException $e) {
    check($e->getMessage() === 'SSH host fingerprint mismatch.', 'SSH rejects unexpected host keys');
}

DB::disconnect();
Redis::purge();
$children = [];
for ($i = 0; $i < 2; $i++) {
    $pid = pcntl_fork();
    if ($pid === 0) {
        DB::purge();
        Redis::purge();
        try {
            app(DeploymentService::class)->queue($application, $user);
            exit(0);
        } catch (ValidationException) {
            exit(2);
        } catch (Throwable $e) {
            fwrite(STDERR, $e->getMessage()."\n");
            exit(3);
        }
    }
    if ($pid < 0) {
        throw new RuntimeException('Cannot fork concurrency test');
    }
    $children[] = $pid;
}
$statuses = [];
foreach ($children as $pid) {
    pcntl_waitpid($pid, $status);
    $statuses[] = pcntl_wexitstatus($status);
}
sort($statuses);
check($statuses === [0, 2], 'MySQL serializes simultaneous deployment requests');
DB::purge();
Redis::purge();
check(Deployment::query()->where('status', DeploymentStatus::Queued)->count() === 1, 'Only one in-flight deployment exists');
check(Queue::size() === 1, 'Only one deployment job is dispatched');
Redis::set('integration:persist', 'survived');
