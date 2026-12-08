<?php

namespace App\Http\Controllers\Api\V1;

use App\Models\Application;
use App\Models\Job;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class JobController
{
    public function index()
    {
        $jobs = Job::where('status', 'active')->orderBy('id')->paginate(50);

        return response()->json(['data' => $jobs->map(fn ($j) => ['id' => $j->id, 'title' => $j->title, 'company' => $j->company, 'salary' => $j->salary ?? 'Not specified', 'location' => $j->location, 'description' => $j->description, 'category' => 'General', 'is_featured' => $j->is_featured ? 1 : 0, 'sort_order' => 0, 'created_at' => $j->created_at->toIso8601String(), 'updated_at' => $j->updated_at->toIso8601String()])->values(), 'next_page' => $jobs->hasMorePages() ? $jobs->currentPage() + 1 : null]);
    }

    public function apply(Request $r, Job $job)
    {
        abort_unless($job->status === 'active', 422, 'This job is no longer accepting applications.');
        $data = $r->validate(['cover_letter' => 'nullable|string|max:10000']);
        $application = DB::transaction(function () use ($r, $job, $data) {
            $currentJob = Job::whereKey($job->id)->lockForUpdate()->firstOrFail();
            abort_unless($currentJob->status === 'active', 422, 'This job is no longer accepting applications.');
            abort_unless(User::whereKey($r->user()->id)->lockForUpdate()->firstOrFail()->is_active, 403, 'Account inactive.');

            return Application::firstOrCreate(['user_id' => $r->user()->id, 'job_id' => $job->id], ['status' => 'applied', 'cover_letter' => $data['cover_letter'] ?? null]);
        });

        return response()->json(['data' => $application], $application->wasRecentlyCreated ? 201 : 200);
    }

    public function applications(Request $r)
    {
        return response()->json(['data' => Application::with('job')->where('user_id', $r->user()->id)->orderBy('id')->paginate(50)]);
    }
}
