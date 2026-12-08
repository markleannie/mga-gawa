<?php

namespace Tests;

use App\Enums\RoleName;
use App\Enums\ServerDriver;
use App\Models\Application;
use App\Models\Role;
use App\Models\Server;
use App\Models\User;
use App\Services\Drivers\FakeServerDriver;
use Database\Seeders\RoleSeeder;
use Illuminate\Foundation\Http\Middleware\ValidateCsrfToken;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\TestCase as BaseTestCase;
use Illuminate\Http\Client\Factory as HttpFactory;
use Illuminate\Support\Facades\Http;

abstract class TestCase extends BaseTestCase
{
    use CreatesApplication;
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->withoutMiddleware(ValidateCsrfToken::class);
        $this->seed(RoleSeeder::class);

        // The SPA authenticates with a cookie session, so requests must look like
        // they originate from a stateful domain for Sanctum to attach the session.
        $this->withHeader('Referer', 'http://localhost');
        $this->withHeader('Origin', 'http://localhost');

        $this->fakeHttp();
        app(FakeServerDriver::class)->operations = [];
        app(FakeServerDriver::class)->failNext = false;
        app(FakeServerDriver::class)->forcedMetrics = null;
    }

    /**
     * Replace every HTTP stub. A fresh factory is installed so later calls do not
     * inherit the previous test's catch-all and shadow a more specific stub.
     *
     * @param  array<string, mixed>  $stubs
     */
    protected function fakeHttp(array $stubs = []): void
    {
        Http::swap(new HttpFactory);
        Http::fake($stubs ?: ['*' => Http::response(['ok' => true], 200)]);
    }

    protected function user(RoleName $role = RoleName::Admin): User
    {
        $roleId = Role::query()->where('name', $role)->value('id');

        return User::factory()->create([
            'role_id' => $roleId,
        ]);
    }

    protected function demoServer(): Server
    {
        return Server::query()->firstOrCreate(
            ['host' => '127.0.0.1', 'ssh_port' => 22],
            [
                'name' => 'test-host',
                'ssh_user' => 'deploy',
                'driver' => ServerDriver::Fake,
                'status' => 'unknown',
                'is_demo' => false,
            ],
        );
    }

    protected function applicationFor(User $owner, ?Server $server = null, array $overrides = []): Application
    {
        $server ??= $this->demoServer();

        return Application::factory()->create(array_merge([
            'server_id' => $server->id,
            'created_by' => $owner->id,
            'deployment_path' => '/opt/apps/test-app',
            'docker_container' => 'test-app',
            'health_check_url' => 'https://example.test/health',
        ], $overrides));
    }
}
