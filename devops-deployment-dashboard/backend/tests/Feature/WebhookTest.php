<?php

namespace Tests\Feature;

use App\Models\GithubIntegration;
use Tests\TestCase;

class WebhookTest extends TestCase
{
    public function test_rejects_missing_signature(): void
    {
        $this->postJson('/api/webhooks/github', [
            'repository' => ['full_name' => 'acme/app'],
        ])->assertStatus(403);
    }

    public function test_rejects_invalid_signature(): void
    {
        $admin = $this->user();
        $application = $this->applicationFor($admin, null, [
            'repository_owner' => 'acme',
            'repository_name' => 'app',
            'branch' => 'main',
        ]);
        GithubIntegration::query()->create([
            'application_id' => $application->id,
            'repository_owner' => 'acme',
            'repository_name' => 'app',
            'webhook_secret' => 'super-secret',
            'webhook_enabled' => true,
        ]);

        $payload = json_encode([
            'ref' => 'refs/heads/main',
            'repository' => ['full_name' => 'acme/app'],
            'after' => str_repeat('b', 40),
        ], JSON_THROW_ON_ERROR);

        $this->call('POST', '/api/webhooks/github', [], [], [], [
            'CONTENT_TYPE' => 'application/json',
            'HTTP_X_HUB_SIGNATURE_256' => 'sha256=deadbeef',
            'HTTP_X_GITHUB_EVENT' => 'push',
            'HTTP_X_GITHUB_DELIVERY' => 'delivery-1',
        ], $payload)->assertStatus(403);
    }

    public function test_accepts_valid_signature_and_queues_deployment(): void
    {
        $admin = $this->user();
        $application = $this->applicationFor($admin, null, [
            'repository_owner' => 'acme',
            'repository_name' => 'app',
            'branch' => 'main',
        ]);
        GithubIntegration::query()->create([
            'application_id' => $application->id,
            'repository_owner' => 'acme',
            'repository_name' => 'app',
            'webhook_secret' => 'super-secret',
            'webhook_enabled' => true,
        ]);

        $payload = json_encode([
            'ref' => 'refs/heads/main',
            'repository' => ['full_name' => 'acme/app'],
            'after' => str_repeat('c', 40),
            'head_commit' => ['message' => 'ship it', 'author' => ['name' => 'dev']],
        ], JSON_THROW_ON_ERROR);

        $digest = 'sha256='.hash_hmac('sha256', $payload, 'super-secret');

        $this->call('POST', '/api/webhooks/github', [], [], [], [
            'CONTENT_TYPE' => 'application/json',
            'HTTP_X_HUB_SIGNATURE_256' => $digest,
            'HTTP_X_GITHUB_EVENT' => 'push',
            'HTTP_X_GITHUB_DELIVERY' => 'delivery-ok',
        ], $payload)->assertOk();

        $this->assertDatabaseHas('deployments', [
            'application_id' => $application->id,
            'trigger_source' => 'webhook',
        ]);
    }

    public function test_ignores_workflow_run_that_did_not_succeed(): void
    {
        $application = $this->integration();

        $payload = json_encode([
            'repository' => ['full_name' => 'acme/app'],
            'workflow_run' => [
                'head_branch' => 'main',
                'head_sha' => str_repeat('d', 40),
                'status' => 'completed',
                'conclusion' => 'failure',
                'display_title' => 'broken build',
            ],
        ], JSON_THROW_ON_ERROR);

        // Must be sent as workflow_run: as a 'push' payload the branch would be missing
        // and the test would pass for the wrong reason (no branch match, not conclusion).
        $this->deliver($payload, 'workflow_run', 'delivery-failed-run')->assertOk();

        $this->assertDatabaseMissing('deployments', [
            'application_id' => $application->id,
            'trigger_source' => 'webhook',
        ]);
    }

    public function test_accepts_successful_workflow_run(): void
    {
        $application = $this->integration();

        $payload = json_encode([
            'repository' => ['full_name' => 'acme/app'],
            'workflow_run' => [
                'head_branch' => 'main',
                'head_sha' => str_repeat('e', 40),
                'status' => 'completed',
                'conclusion' => 'success',
            ],
        ], JSON_THROW_ON_ERROR);

        $this->deliver($payload, 'workflow_run', 'delivery-good-run')->assertOk();

        $this->assertDatabaseHas('deployments', [
            'application_id' => $application->id,
            'trigger_source' => 'webhook',
        ]);
    }

    public function test_ignores_deleted_branch_push(): void
    {
        $application = $this->integration();

        $payload = json_encode([
            'ref' => 'refs/heads/main',
            'repository' => ['full_name' => 'acme/app'],
            'deleted' => true,
            'after' => str_repeat('0', 40),
        ], JSON_THROW_ON_ERROR);

        $this->deliver($payload, 'push', 'delivery-deleted')->assertOk();

        $this->assertDatabaseMissing('deployments', [
            'application_id' => $application->id,
            'trigger_source' => 'webhook',
        ]);
    }

    public function test_ignores_push_with_unrecognised_branch(): void
    {
        $application = $this->integration();

        // A tag push carries "refs/tags/..." so branchFromPayload returns a value
        // that does not match the configured branch.
        $payload = json_encode([
            'ref' => 'refs/tags/v1.0.0',
            'repository' => ['full_name' => 'acme/app'],
            'after' => str_repeat('f', 40),
        ], JSON_THROW_ON_ERROR);

        $this->deliver($payload, 'push', 'delivery-tag')->assertOk();

        $this->assertDatabaseMissing('deployments', [
            'application_id' => $application->id,
            'trigger_source' => 'webhook',
        ]);
    }

    private function integration()
    {
        $admin = $this->user();
        $application = $this->applicationFor($admin, null, [
            'repository_owner' => 'acme',
            'repository_name' => 'app',
            'branch' => 'main',
        ]);
        GithubIntegration::query()->create([
            'application_id' => $application->id,
            'repository_owner' => 'acme',
            'repository_name' => 'app',
            'webhook_secret' => 'super-secret',
            'webhook_enabled' => true,
        ]);

        return $application;
    }

    private function deliver(string $payload, string $event, string $delivery)
    {
        return $this->call('POST', '/api/webhooks/github', [], [], [], [
            'CONTENT_TYPE' => 'application/json',
            'HTTP_X_HUB_SIGNATURE_256' => 'sha256='.hash_hmac('sha256', $payload, 'super-secret'),
            'HTTP_X_GITHUB_EVENT' => $event,
            'HTTP_X_GITHUB_DELIVERY' => $delivery,
        ], $payload);
    }
}
