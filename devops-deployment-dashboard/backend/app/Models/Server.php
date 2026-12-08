<?php

namespace App\Models;

use App\Enums\ServerDriver;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Support\Carbon;

/**
 * @property ServerDriver $driver
 * @property Carbon|null $metrics_collected_at
 */
class Server extends Model
{
    use SoftDeletes;

    protected $fillable = [
        'name',
        'host',
        'ssh_port',
        'ssh_user',
        'ssh_private_key',
        'host_fingerprint',
        'driver',
        'status',
        'is_demo',
        'last_metrics',
        'metrics_collected_at',
    ];

    protected $hidden = [
        'ssh_private_key',
    ];

    protected function casts(): array
    {
        return [
            'driver' => ServerDriver::class,
            'is_demo' => 'boolean',
            'ssh_private_key' => 'encrypted',
            'last_metrics' => 'array',
            'metrics_collected_at' => 'datetime',
        ];
    }

    /** @return HasMany<Application, $this> */
    public function applications(): HasMany
    {
        return $this->hasMany(Application::class);
    }

    /** @return HasMany<ContainerRecord, $this> */
    public function containers(): HasMany
    {
        return $this->hasMany(ContainerRecord::class);
    }
}
