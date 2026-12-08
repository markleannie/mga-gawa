<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('applications', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('slug')->unique();
            $table->text('description')->nullable();
            $table->string('repository_url')->nullable();
            $table->string('repository_owner')->nullable();
            $table->string('repository_name')->nullable();
            $table->string('branch')->default('main');
            $table->string('environment');
            $table->string('docker_image')->nullable();
            $table->string('docker_container')->nullable();
            $table->string('docker_compose_file')->default('docker-compose.yml');
            $table->string('health_check_url')->nullable();
            $table->string('health_check_method')->default('GET');
            $table->unsignedSmallInteger('health_check_timeout')->default(10);
            $table->unsignedSmallInteger('health_check_interval')->default(60);
            $table->string('deployment_path');
            $table->unsignedInteger('port')->nullable();
            $table->string('status')->default('unknown');
            $table->string('current_version')->nullable();
            $table->string('test_command')->nullable();
            $table->text('deploy_env_encrypted')->nullable();
            $table->foreignId('server_id')->constrained('servers');
            $table->foreignId('created_by')->constrained('users');
            $table->boolean('is_demo')->default(false);
            $table->timestamps();
            $table->softDeletes();

            $table->index(['environment', 'status']);
            $table->index('server_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('applications');
    }
};
