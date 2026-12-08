<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        $migration = require __DIR__.'/2026_03_20_000008_create_job_listings_table.php';
        $migration->up();
    }

    public function down(): void
    {
        if (! Schema::hasTable('applications')) {
            Schema::dropIfExists('job_listings');
        }
    }
};
