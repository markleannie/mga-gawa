<?php

namespace App\Models;

use App\Enums\RoleName;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * @property RoleName $name
 */
class Role extends Model
{
    protected $fillable = ['name', 'display_name'];

    protected function casts(): array
    {
        return [
            'name' => RoleName::class,
        ];
    }

    public function isNamed(RoleName $name): bool
    {
        return $this->name === $name;
    }

    /** @return HasMany<User, $this> */
    public function users(): HasMany
    {
        return $this->hasMany(User::class);
    }
}
