<?php

namespace App\Services\GitHub;

use App\Models\GithubIntegration;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class GitHubClient
{
    public function repository(GithubIntegration $integration): ?array
    {
        return $this->get($integration, sprintf(
            '/repos/%s/%s',
            rawurlencode($integration->repository_owner),
            rawurlencode($integration->repository_name),
        ));
    }

    public function latestCommit(GithubIntegration $integration, string $branch): ?array
    {
        return $this->get($integration, sprintf(
            '/repos/%s/%s/commits/%s',
            rawurlencode($integration->repository_owner),
            rawurlencode($integration->repository_name),
            rawurlencode($branch),
        ));
    }

    public function latestWorkflowRun(GithubIntegration $integration, string $branch): ?array
    {
        $payload = $this->get($integration, sprintf(
            '/repos/%s/%s/actions/runs?branch=%s&per_page=1',
            rawurlencode($integration->repository_owner),
            rawurlencode($integration->repository_name),
            rawurlencode($branch),
        ));

        return $payload['workflow_runs'][0] ?? null;
    }

    private function get(GithubIntegration $integration, string $path): ?array
    {
        if (! $integration->hasToken()) {
            return null;
        }

        try {
            $response = Http::timeout(15)
                ->withToken($integration->personal_access_token)
                ->accept('application/vnd.github+json')
                ->withHeaders(['X-GitHub-Api-Version' => '2022-11-28'])
                ->get('https://api.github.com'.$path);

            if (! $response->successful()) {
                Log::notice('github.api_error', ['path' => $path, 'status' => $response->status()]);

                return null;
            }

            return $response->json();
        } catch (\Throwable $e) {
            Log::warning('github.api_exception', ['path' => $path]);

            return null;
        }
    }
}
