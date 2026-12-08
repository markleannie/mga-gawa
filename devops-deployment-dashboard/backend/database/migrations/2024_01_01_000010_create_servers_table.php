<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('servers', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('host');
            $table->unsignedSmallInteger('ssh_port')->default(22);
            $table->string('ssh_user')->default('deploy');
            $table->text('ssh_private_key')->nullable();
            $table->string('host_fingerprint')->nullable();
            $table->string('driver')->default('ssh');
            $table->string('status')->default('unknown');
            $table->boolean('is_demo')->default(false);
            $table->json('last_metrics')->nullable();
            $table->timestamp('metrics_collected_at')->nullable();
            $table->timestamps();
            $table->softDeletes();

            $table->unique(['host', 'ssh_port']);
            $table->index(['driver', 'status']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('servers');
    }
};
