<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Carbon;

/**
 * @property Carbon|null $observed_at
 */
class ContainerRecord extends Model
{
    protected $table = 'containers';

    protected $fillable = [
        'server_id',
        'application_id',
        'container_id',
        'name',
        'image',
        'status',
        'health',
        'cpu_percent',
        'memory_usage_bytes',
        'network_rx_bytes',
        'network_tx_bytes',
        'container_created_at',
        'observed_at',
    ];

    protected function casts(): array
    {
        return [
            'cpu_percent' => 'float',
            'memory_usage_bytes' => 'integer',
            'network_rx_bytes' => 'integer',
            'network_tx_bytes' => 'integer',
            'container_created_at' => 'datetime',
            'observed_at' => 'datetime',
        ];
    }

    /** @return BelongsTo<Server, $this> */
    public function server(): BelongsTo
    {
        return $this->belongsTo(Server::class);
    }

    /** @return BelongsTo<Application, $this> */
    public function application(): BelongsTo
    {
        return $this->belongsTo(Application::class);
    }

    public function scopeVisibleTo($query, User $user)
    {
        $query->whereNotNull('application_id');

        if ($user->isDeveloper()) {
            $query->whereHas('application.assignedUsers', fn ($q) => $q->where('users.id', $user->id));
        }

        return $query;
    }
}
