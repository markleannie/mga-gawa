<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('applications', function (Blueprint $table): void {
            $table->string('image_repository')->nullable()->after('docker_image');
        });

        // Historical rows stored a fully tagged reference in docker_image, and each
        // deployment appended another tag, so values can read "app:aaa:bbb". Recover
        // the base repository so future deployments always build a single tag.
        DB::table('applications')->whereNotNull('docker_image')->orderBy('id')->each(function ($row): void {
            $repository = $this->stripTags((string) $row->docker_image);

            if ($repository !== $row->docker_image) {
                DB::table('applications')->where('id', $row->id)->update(['image_repository' => $repository]);
            }
        });
    }

    public function down(): void
    {
        Schema::table('applications', function (Blueprint $table): void {
            $table->dropColumn('image_repository');
        });
    }

    /**
     * Remove trailing ":tag" segments while preserving a registry port, so
     * "registry:5000/app:v1" yields "registry:5000/app" and "app:aaa:bbb" yields "app".
     */
    private function stripTags(string $reference): string
    {
        while (true) {
            $colon = strrpos($reference, ':');

            if ($colon === false || $colon === 0) {
                return $reference;
            }

            $tail = substr($reference, $colon + 1);

            if ($tail === '' || str_contains($tail, '/')) {
                // A colon followed by a path is a registry host:port, not a tag.
                return $reference;
            }

            $reference = substr($reference, 0, $colon);
        }
    }
};
