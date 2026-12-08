<?php

namespace Tests\Feature;

use App\Enums\RoleName;
use App\Models\AuditLog;
use Tests\TestCase;

class AuditLogTest extends TestCase
{
    public function test_sensitive_actions_are_recorded(): void
    {
        $admin = $this->user();
        $server = $this->demoServer();

        $this->actingAs($admin)->postJson('/api/applications', [
            'name' => 'Audited App',
            'branch' => 'main',
            'environment' => 'development',
            'docker_container' => 'audited-app',
            'deployment_path' => '/opt/apps/audited-app',
            'server_id' => $server->id,
        ])->assertCreated();

        $this->assertTrue(AuditLog::query()->where('action', 'application.created')->exists());
    }

    public function test_non_admin_cannot_read_audit_logs(): void
    {
        $developer = $this->user(RoleName::Developer);

        $this->actingAs($developer)->getJson('/api/audit-logs')->assertForbidden();
    }

    public function test_audit_logs_have_no_update_or_delete_routes(): void
    {
        $admin = $this->user();
        $this->actingAs($admin)->putJson('/api/audit-logs/1', [])->assertNotFound();
        $this->actingAs($admin)->deleteJson('/api/audit-logs/1')->assertNotFound();
    }
}
