<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('containers', function (Blueprint $table) {
            $table->id();
            $table->foreignId('server_id')->constrained()->cascadeOnDelete();
            $table->foreignId('application_id')->nullable()->constrained()->nullOnDelete();
            $table->string('container_id');
            $table->string('name');
            $table->string('image')->nullable();
            $table->string('status')->default('unknown');
            $table->string('health')->default('unknown');
            $table->decimal('cpu_percent', 8, 2)->nullable();
            $table->unsignedBigInteger('memory_usage_bytes')->nullable();
            $table->unsignedBigInteger('network_rx_bytes')->nullable();
            $table->unsignedBigInteger('network_tx_bytes')->nullable();
            $table->timestamp('container_created_at')->nullable();
            $table->timestamp('observed_at')->nullable();
            $table->timestamps();

            $table->unique(['server_id', 'name']);
            $table->index('application_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('containers');
    }
};
