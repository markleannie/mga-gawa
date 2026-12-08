<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\MassPrunable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class DeploymentLog extends Model
{
    use MassPrunable;

    /** Keep logs for deployments that still exist, plus a year of history. */
    public const RETENTION_DAYS = 365;

    protected $fillable = [
        'deployment_id',
        'level',
        'message',
        'logged_at',
    ];

    protected function casts(): array
    {
        return [
            'logged_at' => 'datetime',
        ];
    }

    /** @return BelongsTo<Deployment, $this> */
    public function deployment(): BelongsTo
    {
        return $this->belongsTo(Deployment::class);
    }

    public function prunable(): Builder
    {
        return static::query()
            ->where('logged_at', '<', now()->subDays(self::RETENTION_DAYS))
            ->whereDoesntHave('deployment');
    }
}
