<?php

namespace App\Models;

use App\Enums\RoleName;
use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasApiTokens, HasFactory, \Laravel\Fortify\TwoFactorAuthenticatable, Notifiable, SoftDeletes;

    protected $fillable = [
        'name',
        'email',
        'password',
        'role_id',
    ];

    protected $hidden = [
        'password',
        'remember_token',
        'two_factor_secret',
        'two_factor_recovery_codes',
    ];

    protected function casts(): array
    {
        return [
            'two_factor_confirmed_at' => 'datetime',
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
        ];
    }

    /** @return BelongsTo<Role, $this> */
    public function role(): BelongsTo
    {
        return $this->belongsTo(Role::class);
    }

    /** @return BelongsToMany<Application, $this> */
    public function applications(): BelongsToMany
    {
        return $this->belongsToMany(Application::class)->withTimestamps();
    }

    /** @return HasMany<Deployment, $this> */
    public function deployments(): HasMany
    {
        return $this->hasMany(Deployment::class, 'triggered_by');
    }

    public function isAdmin(): bool
    {
        return $this->role?->isNamed(RoleName::Admin) ?? false;
    }

    public function isDeveloper(): bool
    {
        return $this->role?->name === RoleName::Developer;
    }

    public function isViewer(): bool
    {
        return $this->role?->name === RoleName::Viewer;
    }

    public function canMutateInfrastructure(): bool
    {
        return $this->isAdmin();
    }

    public function assignedTo(Application $application): bool
    {
        if ($this->isAdmin()) {
            return true;
        }

        return $this->applications()->where('applications.id', $application->id)->exists();
    }
}
