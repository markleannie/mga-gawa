<?php

namespace Tests\Feature;

use App\Enums\RoleName;
use App\Models\GithubIntegration;
use Tests\TestCase;

class ApplicationTest extends TestCase
{
    public function test_admin_can_create_application_without_exposing_secrets(): void
    {
        $admin = $this->user();
        $server = $this->demoServer();

        $response = $this->actingAs($admin)->postJson('/api/applications', [
            'name' => 'Portfolio API',
            'branch' => 'main',
            'environment' => 'production',
            'docker_container' => 'portfolio-api',
            'deployment_path' => '/opt/apps/portfolio-api',
            'server_id' => $server->id,
            'repository_owner' => 'acme',
            'repository_name' => 'portfolio-api',
            'github_token' => 'ghp_secret_token_value',
            'webhook_secret' => 'webhook-secret',
        ]);

        $response->assertCreated()
            ->assertJsonMissing(['ghp_secret_token_value'])
            ->assertJsonMissing(['webhook-secret']);

        $integration = GithubIntegration::query()->first();
        $this->assertNotNull($integration);
        $this->assertSame('ghp_secret_token_value', $integration->personal_access_token);
    }

    public function test_rejects_path_outside_deploy_root(): void
    {
        $admin = $this->user();
        $server = $this->demoServer();

        $this->actingAs($admin)->postJson('/api/applications', [
            'name' => 'Bad Path',
            'branch' => 'main',
            'environment' => 'staging',
            'docker_container' => 'bad-path',
            'deployment_path' => '/tmp/escape',
            'server_id' => $server->id,
        ])->assertStatus(422);
    }

    public function test_index_is_paginated(): void
    {
        $admin = $this->user();
        $this->applicationFor($admin);

        $this->actingAs($admin)->getJson('/api/applications')
            ->assertOk()
            ->assertJsonPath('success', true);
    }

    public function test_update_rejects_path_outside_deploy_root(): void
    {
        $admin = $this->user();
        $application = $this->applicationFor($admin);

        $this->actingAs($admin)->putJson('/api/applications/'.$application->id, [
            'deployment_path' => '/tmp/escape',
        ])->assertStatus(422);

        $this->assertSame('/opt/apps/test-app', $application->fresh()->deployment_path);
    }

    public function test_index_hides_applications_from_unassigned_developers(): void
    {
        $admin = $this->user();
        $developer = $this->user(RoleName::Developer);
        $assigned = $this->applicationFor($admin, overrides: ['name' => 'Mine']);
        $assigned->assignedUsers()->attach($developer->id);
        $this->applicationFor($admin, overrides: ['name' => 'Theirs']);

        $response = $this->actingAs($developer)->getJson('/api/applications')->assertOk();
        $names = collect($response->json('data.data'))->pluck('name');

        $this->assertSame(['Mine'], $names->all());
    }

    public function test_show_serializes_null_relations_as_null(): void
    {
        $admin = $this->user();
        $application = $this->applicationFor($admin);

        $this->actingAs($admin)->getJson('/api/applications/'.$application->id)
            ->assertOk()
            ->assertJsonPath('data.github', null)
            ->assertJsonPath('data.latest_deployment', null);
    }
}
