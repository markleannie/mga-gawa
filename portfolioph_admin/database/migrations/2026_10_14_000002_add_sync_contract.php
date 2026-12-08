<?php

use App\Models\Portfolio;
use App\Models\PortfolioItem;
use App\Services\SyncService;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('portfolios', function (Blueprint $t) {
            $t->unsignedInteger('revision')->default(1);
            $t->uuid('client_id')->nullable();
            $t->foreignId('reviewer_id')->nullable()->constrained('users');
            $t->unique(['user_id', 'client_id']);
        });
        Schema::table('portfolio_items', function (Blueprint $t) {
            $t->unsignedInteger('revision')->default(1);
            $t->uuid('client_id')->nullable();
            $t->unique(['portfolio_id', 'client_id']);
        });
        Schema::create('account_documents', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained();
            $t->string('kind');
            $t->json('content');
            $t->unsignedInteger('revision')->default(1);
            $t->timestamps();
            $t->unique(['user_id', 'kind']);
        });
        Schema::create('sync_events', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained();
            $t->string('entity');
            $t->unsignedBigInteger('entity_id');
            $t->json('payload');
            $t->timestamp('created_at');
            $t->index(['user_id', 'id']);
        });
        Schema::create('sync_receipts', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained();
            $t->uuid('operation_id');
            $t->string('request_hash', 64);
            $t->json('response');
            $t->timestamps();
            $t->unique(['user_id', 'operation_id']);
        });
        foreach (Portfolio::withTrashed()->get() as $p) {
            app(SyncService::class)->record($p->user_id, 'portfolio', $p->id, $p->toArray());
            foreach (PortfolioItem::withTrashed()->where('portfolio_id', $p->id)->where('type', 'project')->get() as $item) {
                app(SyncService::class)->record($p->user_id, 'project', $item->id, $item->toArray());
            }
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('sync_receipts');
        Schema::dropIfExists('sync_events');
        Schema::dropIfExists('account_documents');
        Schema::table('portfolio_items', fn (Blueprint $t) => $t->dropColumn(['revision', 'client_id']));
        Schema::table('portfolios', function (Blueprint $t) {
            $t->dropForeign(['reviewer_id']);
            $t->dropColumn(['revision', 'client_id', 'reviewer_id']);
        });
    }
};
