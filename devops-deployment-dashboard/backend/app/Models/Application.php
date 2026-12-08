<?php

namespace App\Models;

use App\Enums\ApplicationEnvironment;
use App\Enums\ApplicationStatus;
use App\Enums\HealthStatus;
use App\Services\PathGuard;
use Database\Factories\ApplicationFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Support\Str;

/**
 * @property ApplicationEnvironment $environment
 * @property ApplicationStatus $status
 */
class Application extends Model
{
    /** @use HasFactory<ApplicationFactory> */
    use HasFactory, SoftDeletes;

    protected $fillable = [
        'name',
        'slug',
        'description',
        'repository_url',
        'repository_owner',
        'repository_name',
        'branch',
        'environment',
        'docker_image',
        'image_repository',
        'docker_container',
        'docker_compose_file',
        'health_check_url',
        'health_check_method',
        'health_check_timeout',
        'health_check_interval',
        'deployment_path',
        'port',
        'status',
        'current_version',
        'test_command',
        'deploy_env_encrypted',
        'server_id',
        'created_by',
        'is_demo',
    ];

    protected $hidden = [
        'deploy_env_encrypted',
    ];

    protected function casts(): array
    {
        return [
            'environment' => ApplicationEnvironment::class,
            'status' => ApplicationStatus::class,
            'is_demo' => 'boolean',
            'port' => 'integer',
            'deploy_env_encrypted' => 'encrypted:array',
        ];
    }

    protected static function booted(): void
    {
        static::creating(function (Application $application): void {
            if (blank($application->slug)) {
                $application->slug = Str::slug($application->name).'-'.Str::lower(Str::random(6));
            }
        });

        // docker_image is what currently runs, image_repository is the bare
        // repository new deployments tag from. Normalise the two so a tag
        // supplied by an operator cannot leak into the repository and compound.
        static::saving(function (Application $application): void {
            $repository = $application->image_repository ?: $application->docker_image;

            if (blank($repository)) {
                $application->image_repository = null;

                return;
            }

            try {
                $application->image_repository = PathGuard::imageRepository($repository);
            } catch (\InvalidArgumentException) {
                // Leave the operator's value untouched; request validation and
                // PathGuard::buildImageTag will surface the problem.
            }
        });
    }

    /** @return BelongsTo<Server, $this> */
    public function server(): BelongsTo
    {
        return $this->belongsTo(Server::class);
    }

    /** @return BelongsTo<User, $this> */
    public function creator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    /** @return BelongsToMany<User, $this> */
    public function assignedUsers(): BelongsToMany
    {
        return $this->belongsToMany(User::class)->withTimestamps();
    }

    /** @return HasOne<GithubIntegration, $this> */
    public function githubIntegration(): HasOne
    {
        return $this->hasOne(GithubIntegration::class);
    }

    /** @return HasMany<Deployment, $this> */
    public function deployments(): HasMany
    {
        return $this->hasMany(Deployment::class);
    }

    /** @return HasMany<HealthCheck, $this> */
    public function healthChecks(): HasMany
    {
        return $this->hasMany(HealthCheck::class);
    }

    /** @return HasOne<HealthCheck, $this> */
    public function latestHealthCheck(): HasOne
    {
        return $this->hasOne(HealthCheck::class)->latestOfMany('checked_at');
    }

    /** @return HasOne<Deployment, $this> */
    public function latestDeployment(): HasOne
    {
        return $this->hasOne(Deployment::class)->latestOfMany();
    }

    /** @return HasMany<ContainerRecord, $this> */
    public function containerRecords(): HasMany
    {
        return $this->hasMany(ContainerRecord::class);
    }

    public function latestHealthStatus(): HealthStatus
    {
        return $this->latestHealthCheck?->status ?? HealthStatus::Unknown;
    }

    public function scopeVisibleTo($query, User $user)
    {
        if ($user->isDeveloper()) {
            $query->whereHas('assignedUsers', fn ($q) => $q->where('users.id', $user->id));
        }

        return $query;
    }
}
