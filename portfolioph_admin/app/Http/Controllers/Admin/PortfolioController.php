<?php

namespace App\Http\Controllers\Admin;

use App\Models\Activity;
use App\Models\Portfolio;
use App\Models\User;
use App\Services\SyncService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Gate;

class PortfolioController
{
    public function index(Request $r)
    {
        $status = $r->get('status', 'pending');
        $portfolios = Portfolio::with('user')->where('status', $status)->latest()->paginate(12);

        return view('admin.portfolios.index', compact('portfolios', 'status'));
    }

    public function show(Portfolio $portfolio)
    {
        Gate::authorize('moderate', $portfolio);

        return view('admin.portfolios.show', compact('portfolio'));
    }

    public function approve(Request $r, Portfolio $portfolio)
    {
        return $this->moderate($r, $portfolio, 'approved');
    }

    public function reject(Request $r, Portfolio $portfolio)
    {
        $r->validate(['reason' => 'required|string|max:1000']);

        return $this->moderate($r, $portfolio, 'rejected');
    }

    private function moderate(Request $r, Portfolio $p, string $status)
    {
        Gate::authorize('moderate', $p);
        DB::transaction(function () use ($r, $p, $status) {
            User::whereKey($p->user_id)->lockForUpdate()->firstOrFail();
            $p->refresh();
            abort_unless($p->status === 'pending', 422, 'Only pending portfolios can be reviewed.');
            $p->update(['status' => $status, 'reviewed_at' => now(), 'reviewer_id' => $r->user()->id, 'rejection_reason' => $status === 'rejected' ? $r->input('reason') : null, 'revision' => $p->revision + 1]);
            app(SyncService::class)->record($p->user_id, 'portfolio', $p->id, $p->toArray());
            Activity::create(['user_id' => $r->user()->id, 'action' => 'portfolio_'.$status, 'description' => 'Reviewed portfolio '.$p->id, 'ip_address' => $r->ip(), 'user_agent' => substr((string) $r->userAgent(), 0, 255)]);
        });

        return back()->with('success', "Portfolio {$status}.");
    }
}
