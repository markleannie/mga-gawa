<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class GithubIntegration extends Model
{
    protected $fillable = [
        'application_id',
        'personal_access_token',
        'webhook_secret',
        'repository_owner',
        'repository_name',
        'default_branch',
        'webhook_enabled',
        'last_synced_at',
    ];

    protected $hidden = [
        'personal_access_token',
        'webhook_secret',
    ];

    protected function casts(): array
    {
        return [
            'personal_access_token' => 'encrypted',
            'webhook_secret' => 'encrypted',
            'webhook_enabled' => 'boolean',
            'last_synced_at' => 'datetime',
        ];
    }

    /** @return BelongsTo<Application, $this> */
    public function application(): BelongsTo
    {
        return $this->belongsTo(Application::class);
    }

    public function hasToken(): bool
    {
        return filled($this->personal_access_token);
    }

    public function hasWebhookSecret(): bool
    {
        return filled($this->webhook_secret);
    }
}
