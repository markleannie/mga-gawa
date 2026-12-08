<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\Cache;
use RuntimeException;
use Tests\TestCase;

class ReadinessTest extends TestCase
{
    public function test_reports_ready_when_dependencies_are_up(): void
    {
        $this->getJson('/api/ready')
            ->assertOk()
            ->assertJsonPath('status', 'ready')
            ->assertJsonPath('checks.database', 'ok')
            ->assertJsonPath('checks.cache', 'ok')
            ->assertJsonPath('checks.queue', 'ok');
    }

    public function test_reports_degraded_when_a_dependency_fails(): void
    {
        Cache::shouldReceive('put')->andThrow(new RuntimeException('cache down'));

        $this->getJson('/api/ready')
            ->assertStatus(503)
            ->assertJsonPath('status', 'degraded')
            ->assertJsonPath('checks.database', 'ok')
            ->assertJsonPath('checks.cache', 'error');
    }
}
