<?php

namespace Tests\Feature;

use App\Enums\RoleName;
use Tests\TestCase;

class AuthorizationTest extends TestCase
{
    public function test_viewer_cannot_create_applications(): void
    {
        $viewer = $this->user(RoleName::Viewer);
        $server = $this->demoServer();

        $this->actingAs($viewer)->postJson('/api/applications', [
            'name' => 'Blocked',
            'branch' => 'main',
            'environment' => 'production',
            'docker_container' => 'blocked-app',
            'deployment_path' => '/opt/apps/blocked',
            'server_id' => $server->id,
        ])->assertForbidden();
    }

    public function test_developer_cannot_manage_users(): void
    {
        $developer = $this->user(RoleName::Developer);

        $this->actingAs($developer)->getJson('/api/users')->assertForbidden();
    }

    public function test_developer_cannot_deploy_unassigned_application(): void
    {
        $admin = $this->user();
        $developer = $this->user(RoleName::Developer);
        $application = $this->applicationFor($admin);

        $this->actingAs($developer)->postJson('/api/applications/'.$application->id.'/deploy')
            ->assertForbidden();
    }

    public function test_developer_can_deploy_assigned_application(): void
    {
        $admin = $this->user();
        $developer = $this->user(RoleName::Developer);
        $application = $this->applicationFor($admin);
        $application->assignedUsers()->attach($developer->id);

        $this->actingAs($developer)->postJson('/api/applications/'.$application->id.'/deploy')
            ->assertStatus(202);
    }

    public function test_viewer_cannot_deploy(): void
    {
        $admin = $this->user();
        $viewer = $this->user(RoleName::Viewer);
        $application = $this->applicationFor($admin);

        $this->actingAs($viewer)->postJson('/api/applications/'.$application->id.'/deploy')
            ->assertForbidden();
    }
}
