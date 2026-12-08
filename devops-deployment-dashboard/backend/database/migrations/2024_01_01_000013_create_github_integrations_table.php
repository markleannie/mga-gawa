<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('github_integrations', function (Blueprint $table) {
            $table->id();
            $table->foreignId('application_id')->unique()->constrained()->cascadeOnDelete();
            $table->text('personal_access_token')->nullable();
            $table->text('webhook_secret')->nullable();
            $table->string('repository_owner');
            $table->string('repository_name');
            $table->string('default_branch')->default('main');
            $table->boolean('webhook_enabled')->default(true);
            $table->timestamp('last_synced_at')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('github_integrations');
    }
};
