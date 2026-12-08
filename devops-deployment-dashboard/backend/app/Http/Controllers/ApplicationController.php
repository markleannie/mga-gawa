<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreApplicationRequest;
use App\Http\Requests\UpdateApplicationRequest;
use App\Http\Resources\ApplicationResource;
use App\Http\Resources\DeploymentResource;
use App\Models\Application;
use App\Services\AuditLogger;
use App\Services\DeploymentService;
use App\Services\GitHub\GitHubClient;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ApplicationController extends Controller
{
    public function index(Request $request)
    {
        $this->authorize('viewAny', Application::class);
        $query = Application::query()
            ->visibleTo($request->user())
            ->with(['server', 'latestHealthCheck', 'latestDeployment', 'githubIntegration']);

        if ($request->filled('environment')) {
            $query->where('environment', $request->string('environment'));
        }
        if ($request->filled('q')) {
            $q = $request->string('q');
            $query->where(function ($builder) use ($q) {
                $builder->where('name', 'like', '%'.$q.'%')->orWhere('slug', 'like', '%'.$q.'%');
            });
        }

        $sort = in_array($request->get('sort'), ['name', 'created_at', 'updated_at'], true) ? $request->get('sort') : 'name';

        return $this->ok(ApplicationResource::collection($query->orderBy($sort)->paginate(20))->response()->getData(true));
    }

    public function store(StoreApplicationRequest $request, AuditLogger $audit)
    {
        $data = $request->validated();
        $assignees = $data['assignee_ids'] ?? [];
        $token = $data['github_token'] ?? null;
        $secret = $data['webhook_secret'] ?? null;
        unset($data['assignee_ids'], $data['github_token'], $data['webhook_secret']);
        $data['created_by'] = $request->user()->id;
        $data['is_demo'] = false;

        $application = DB::transaction(function () use ($data, $assignees, $token, $secret): Application {
            $application = Application::query()->create($data);
            $application->assignedUsers()->sync($assignees);
            $this->syncGithub($application, $token, $secret);

            return $application;
        });

        $audit->record('application.created', $request->user(), Application::class, $application->id);

        return $this->ok(new ApplicationResource($application->load(['server', 'githubIntegration'])), 'Application created.', 201);
    }

    public function show(Application $application)
    {
        $this->authorize('view', $application);

        return $this->ok(new ApplicationResource($application->load([
            'server', 'githubIntegration', 'latestHealthCheck', 'latestDeployment.triggerer', 'assignedUsers.role',
        ])));
    }

    public function update(UpdateApplicationRequest $request, Application $application, AuditLogger $audit)
    {
        $data = $request->validated();
        $assignees = $data['assignee_ids'] ?? null;
        $token = $data['github_token'] ?? null;
        $secret = $data['webhook_secret'] ?? null;
        unset($data['assignee_ids'], $data['github_token'], $data['webhook_secret']);
        DB::transaction(function () use ($application, $data, $assignees, $token, $secret): void {
            $application->update($data);
            if (is_array($assignees)) {
                $application->assignedUsers()->sync($assignees);
            }
            $this->syncGithub($application, $token, $secret);
        });

        $audit->record('application.updated', $request->user(), Application::class, $application->id);

        return $this->ok(new ApplicationResource($application->fresh()->load(['server', 'githubIntegration'])));
    }

    public function destroy(Request $request, Application $application, AuditLogger $audit)
    {
        $this->authorize('delete', $application);
        $application->delete();
        $audit->record('application.deleted', $request->user(), Application::class, $application->id);

        return $this->ok(null, 'Application deleted.');
    }

    public function deployments(Application $application)
    {
        $this->authorize('view', $application);

        $items = $application->deployments()->with('triggerer')->latest()->orderByDesc('id')->paginate(20);

        return $this->ok(DeploymentResource::collection($items)->response()->getData(true));
    }

    public function deploy(Request $request, Application $application, DeploymentService $deployments)
    {
        $this->authorize('deploy', $application);
        $deployment = $deployments->queue($application, $request->user(), 'manual');

        return $this->accepted(new DeploymentResource($deployment->load('triggerer')), 'Deployment queued.');
    }

    public function githubStatus(Application $application, GitHubClient $github)
    {
        $this->authorize('view', $application);
        $integration = $application->githubIntegration;
        if (! $integration || ! $integration->hasToken()) {
            return $this->ok(['available' => false, 'reason' => 'Unavailable']);
        }

        $repo = $github->repository($integration);
        $commit = $github->latestCommit($integration, $application->branch);
        $run = $github->latestWorkflowRun($integration, $application->branch);
        $integration->update(['last_synced_at' => now()]);

        return $this->ok([
            'available' => $repo !== null,
            'repository' => $repo ? [
                'full_name' => $repo['full_name'] ?? null,
                'default_branch' => $repo['default_branch'] ?? null,
                'private' => $repo['private'] ?? null,
            ] : null,
            'commit' => $commit ? [
                'sha' => $commit['sha'] ?? null,
                'message' => $commit['commit']['message'] ?? null,
                'author' => $commit['commit']['author']['name'] ?? null,
            ] : null,
            'workflow' => $run ? [
                'status' => $run['status'] ?? null,
                'conclusion' => $run['conclusion'] ?? null,
                'html_url' => $run['html_url'] ?? null,
            ] : null,
        ]);
    }

    private function syncGithub(Application $application, ?string $token, ?string $secret): void
    {
        if (! $application->repository_owner || ! $application->repository_name) {
            return;
        }
        $integration = $application->githubIntegration()->firstOrNew([]);
        $integration->repository_owner = $application->repository_owner;
        $integration->repository_name = $application->repository_name;
        $integration->default_branch = $application->branch;
        if (filled($token)) {
            $integration->personal_access_token = $token;
        }
        if (filled($secret)) {
            $integration->webhook_secret = $secret;
        }
        $integration->application_id = $application->id;
        $integration->save();
    }
}
