<?php

namespace App\Http\Controllers;

use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Queue;
use Throwable;

class ReadinessController extends Controller
{
    /**
     * Readiness probe: unlike Laravel's /up (which only proves PHP-FPM is
     * responding), this confirms the dependencies the app needs at runtime.
     */
    public function __invoke(): JsonResponse
    {
        $checks = [
            'database' => $this->probe(fn () => DB::select('select 1')),
            'cache' => $this->probe(function (): void {
                $key = 'readiness:'.gethostname();
                Cache::put($key, 'ok', 5);
                Cache::get($key);
            }),
            // Proves the queue backend is reachable, not that a worker is alive.
            // Depth cannot distinguish a drained queue from a dead worker, so
            // stalled deployments are reported by the dashboard instead.
            'queue' => $this->probe(fn () => Queue::size()),
        ];

        $ready = ! in_array('error', $checks, true);

        return response()->json([
            'status' => $ready ? 'ready' : 'degraded',
            'checks' => $checks,
        ], $ready ? 200 : 503);
    }

    /**
     * @param  callable(): mixed  $callback
     */
    private function probe(callable $callback): string
    {
        try {
            $callback();

            return 'ok';
        } catch (Throwable) {
            return 'error';
        }
    }
}
