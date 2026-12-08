<?php

namespace App\Models;

use App\Enums\DeploymentStatus;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Carbon;

/**
 * @property DeploymentStatus $status
 * @property Carbon|null $started_at
 * @property Carbon|null $finished_at
 */
class Deployment extends Model
{
    protected $fillable = [
        'application_id',
        'version',
        'commit_sha',
        'commit_message',
        'commit_author',
        'branch',
        'status',
        'trigger_source',
        'triggered_by',
        'image_tag',
        'started_at',
        'finished_at',
        'duration',
        'error_message',
        'rolled_back_from_id',
    ];

    protected function casts(): array
    {
        return [
            'status' => DeploymentStatus::class,
            'started_at' => 'datetime',
            'finished_at' => 'datetime',
        ];
    }

    /** @return BelongsTo<Application, $this> */
    public function application(): BelongsTo
    {
        return $this->belongsTo(Application::class);
    }

    /** @return BelongsTo<User, $this> */
    public function triggerer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'triggered_by');
    }

    /** @return HasMany<DeploymentLog, $this> */
    public function logs(): HasMany
    {
        return $this->hasMany(DeploymentLog::class);
    }

    /** @return BelongsTo<self, $this> */
    public function rolledBackFrom(): BelongsTo
    {
        return $this->belongsTo(self::class, 'rolled_back_from_id');
    }

    public function elapsedSeconds(): ?int
    {
        return $this->started_at ? max(0, (int) $this->started_at->diffInSeconds(now())) : null;
    }

    public function isSuccessful(): bool
    {
        return $this->status === DeploymentStatus::Success;
    }
}
