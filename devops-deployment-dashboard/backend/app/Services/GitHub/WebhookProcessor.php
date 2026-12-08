<?php

namespace App\Services\GitHub;

use App\Models\Application;
use App\Models\GithubIntegration;
use App\Services\AuditLogger;
use App\Services\DeploymentService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;
use RuntimeException;

class WebhookProcessor
{
    public function __construct(
        private DeploymentService $deployments,
        private AuditLogger $audit,
    ) {}

    public function handle(Request $request): void
    {
        $raw = $request->getContent();
        $payload = json_decode($raw, true);
        if (! is_array($payload)) {
            throw new RuntimeException('Invalid webhook payload.');
        }

        $repo = $payload['repository']['full_name'] ?? null;
        if (! is_string($repo) || ! str_contains($repo, '/')) {
            throw new RuntimeException('Repository missing from webhook.');
        }
        [$owner, $name] = explode('/', $repo, 2);

        $integration = GithubIntegration::query()
            ->where('repository_owner', $owner)
            ->where('repository_name', $name)
            ->where('webhook_enabled', true)
            ->first();

        if (! $integration || ! $integration->hasWebhookSecret()) {
            throw new RuntimeException('Unknown repository webhook.');
        }

        $this->assertSignature($request, $raw, $integration->webhook_secret);
        $this->assertNotReplay($request);

        $event = $request->header('X-GitHub-Event');
        if ($event === 'ping') {
            return;
        }

        if ($event !== 'push' && $event !== 'workflow_run') {
            return;
        }

        // A red CI run must never reach production.
        if ($event === 'workflow_run') {
            $conclusion = $payload['workflow_run']['conclusion'] ?? null;
            if ($conclusion !== 'success') {
                Log::info('webhook.ignored_workflow_conclusion', [
                    'conclusion' => $conclusion,
                    'status' => $payload['workflow_run']['status'] ?? null,
                ]);

                return;
            }
        }

        // A deleted branch reports an all-zero sha, which would otherwise be
        // deployed as the tag ":000000000000".
        if ($event === 'push' && ($payload['deleted'] ?? false)) {
            Log::info('webhook.ignored_deleted_ref', ['ref' => $payload['ref'] ?? null]);

            return;
        }

        $branch = $this->branchFromPayload($payload);
        $application = $integration->application;

        // Fail closed: an unrecognised payload must not deploy.
        if ($branch === null || $branch !== $application->branch) {
            Log::info('webhook.ignored_branch', ['branch' => $branch, 'expected' => $application->branch]);

            return;
        }

        $sha = $payload['after'] ?? ($payload['workflow_run']['head_sha'] ?? null);
        if (is_string($sha) && trim($sha, '0') === '') {
            Log::info('webhook.ignored_null_sha', ['branch' => $branch]);

            return;
        }
        $message = $payload['head_commit']['message'] ?? ($payload['workflow_run']['display_title'] ?? null);
        $author = $payload['head_commit']['author']['name'] ?? ($payload['sender']['login'] ?? null);

        $this->audit->record('webhook.accepted', null, Application::class, $application->id, [
            'event' => $event,
        ]);

        $this->deployments->queue(
            $application,
            null,
            'webhook',
            is_string($sha) ? $sha : null,
            is_string($message) ? $message : null,
            is_string($author) ? $author : null,
        );
    }

    private function assertSignature(Request $request, string $raw, string $secret): void
    {
        $header = $request->header('X-Hub-Signature-256');
        if (! is_string($header) || ! str_starts_with($header, 'sha256=')) {
            throw new RuntimeException('Missing webhook signature.');
        }
        $expected = 'sha256='.hash_hmac('sha256', $raw, $secret);
        if (! hash_equals($expected, $header)) {
            throw new RuntimeException('Invalid webhook signature.');
        }
    }

    private function assertNotReplay(Request $request): void
    {
        $delivery = $request->header('X-GitHub-Delivery');
        $maxAge = (int) config('devops.github_webhook_max_age', 300);
        if (! is_string($delivery) || $delivery === '') {
            throw new RuntimeException('Missing webhook delivery id.');
        }
        if (! Cache::add('github_webhook:'.$delivery, 1, $maxAge)) {
            throw new RuntimeException('Duplicate webhook delivery.');
        }
    }

    private function branchFromPayload(array $payload): ?string
    {
        if (isset($payload['ref']) && is_string($payload['ref'])) {
            return str_replace('refs/heads/', '', $payload['ref']);
        }
        if (isset($payload['workflow_run']['head_branch']) && is_string($payload['workflow_run']['head_branch'])) {
            return $payload['workflow_run']['head_branch'];
        }

        return null;
    }
}
