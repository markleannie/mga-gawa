<?php

namespace App\Models;

use App\Enums\HealthStatus;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\MassPrunable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Carbon;

/**
 * @property HealthStatus $status
 * @property Carbon $checked_at
 */
class HealthCheck extends Model
{
    use MassPrunable;

    /** Polling every minute adds a row per application per interval forever. */
    public const RETENTION_DAYS = 30;

    protected $fillable = [
        'application_id',
        'status',
        'http_status',
        'latency_ms',
        'failure_reason',
        'checked_at',
    ];

    protected function casts(): array
    {
        return [
            'status' => HealthStatus::class,
            'checked_at' => 'datetime',
        ];
    }

    /** @return BelongsTo<Application, $this> */
    public function application(): BelongsTo
    {
        return $this->belongsTo(Application::class);
    }

    public function prunable(): Builder
    {
        return static::query()->where('checked_at', '<', now()->subDays(self::RETENTION_DAYS));
    }
}
