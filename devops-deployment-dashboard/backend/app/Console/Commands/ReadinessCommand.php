<?php

namespace App\Console\Commands;

use App\Http\Controllers\ReadinessController;
use Illuminate\Console\Command;

class ReadinessCommand extends Command
{
    protected $signature = 'app:ready';

    protected $description = 'Check database, cache and queue readiness';

    public function handle(ReadinessController $readiness): int
    {
        return $readiness()->getStatusCode() === 200 ? self::SUCCESS : self::FAILURE;
    }
}
