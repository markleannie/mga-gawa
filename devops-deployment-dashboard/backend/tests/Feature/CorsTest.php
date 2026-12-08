<?php

namespace Tests\Feature;

use Tests\TestCase;

class CorsTest extends TestCase
{
    public function test_preflight_allows_only_configured_origins_with_credentials(): void
    {
        config(['cors.allowed_origins' => ['https://dashboard.example.com']]);
        $this->withHeaders(['Origin' => 'https://dashboard.example.com', 'Access-Control-Request-Method' => 'POST'])
            ->options('/api/auth/login')->assertNoContent()
            ->assertHeader('Access-Control-Allow-Origin', 'https://dashboard.example.com')
            ->assertHeader('Access-Control-Allow-Credentials', 'true');
        $this->withHeaders(['Origin' => 'https://untrusted.example.com', 'Access-Control-Request-Method' => 'POST'])
            ->options('/api/auth/login')->assertHeader('Access-Control-Allow-Origin', 'https://dashboard.example.com');
    }
}
