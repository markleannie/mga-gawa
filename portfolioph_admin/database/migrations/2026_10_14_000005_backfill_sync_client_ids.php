<?php

use App\Models\Portfolio;
use App\Models\PortfolioItem;
use App\Models\User;
use App\Services\SyncService;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

return new class extends Migration
{
    public function up(): void
    {
        foreach (User::withTrashed()->get() as $user) {
            DB::transaction(function () use ($user) {
                User::withTrashed()->whereKey($user->id)->lockForUpdate()->first();
                foreach (Portfolio::withTrashed()->where('user_id', $user->id)->get() as $p) {
                    if (! $p->client_id) {
                        $p->update(['client_id' => Str::uuid()->toString(), 'revision' => $p->revision + 1]);
                        app(SyncService::class)->record($user->id, 'portfolio', $p->id, $p->toArray());
                    }
                    foreach (PortfolioItem::withTrashed()->where('portfolio_id', $p->id)->whereNull('client_id')->get() as $item) {
                        $item->update(['client_id' => Str::uuid()->toString(), 'revision' => $item->revision + 1]);
                        app(SyncService::class)->record($user->id, 'project', $item->id, $item->toArray());
                    }
                }
            });
        }
    }

    public function down(): void
    { /* Stable identities are preserved on rollback. */
    }
};
