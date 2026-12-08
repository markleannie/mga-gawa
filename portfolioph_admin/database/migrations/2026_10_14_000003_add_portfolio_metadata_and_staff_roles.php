<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $t) {
            $t->string('role', 32)->default('user')->change();
        });
        Schema::table('portfolios', function (Blueprint $t) {
            $t->string('template_id')->nullable();
            $t->boolean('is_public')->default(false);
            $t->string('custom_url')->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('portfolios', fn (Blueprint $t) => $t->dropColumn(['template_id', 'is_public', 'custom_url']));
        // Do not narrow roles on rollback: existing authorized staff records are retained.
    }
};
