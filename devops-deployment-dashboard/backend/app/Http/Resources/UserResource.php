<?php

namespace App\Http\Resources;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin User */
class UserResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'email' => $this->email,
            'role' => $this->role?->name?->value,
            'role_display' => $this->role?->display_name,
            'two_factor_enabled' => $this->two_factor_confirmed_at !== null,
            'two_factor_required' => (bool) config('devops.require_privileged_mfa') && ($this->isAdmin() || $this->isDeveloper()),
            'created_at' => $this->created_at,
        ];
    }
}
