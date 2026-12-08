<?php

namespace Tests\Feature;

use App\Enums\RoleName;
use Tests\TestCase;

class AuthenticationTest extends TestCase
{
    public function test_login_succeeds_with_valid_credentials(): void
    {
        $user = $this->user();

        $this->postJson('/api/auth/login', [
            'email' => $user->email,
            'password' => 'passwordpassword',
        ])->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.email', $user->email)
            ->assertJsonMissingPath('data.password');
    }

    public function test_login_fails_with_invalid_password(): void
    {
        $user = $this->user();

        $this->postJson('/api/auth/login', [
            'email' => $user->email,
            'password' => 'wrong-password',
        ])->assertStatus(422);
    }

    public function test_me_requires_authentication(): void
    {
        $this->getJson('/api/auth/me')->assertUnauthorized();
    }

    public function test_unauthenticated_requests_return_the_json_envelope(): void
    {
        $this->getJson('/api/auth/me')
            ->assertUnauthorized()
            ->assertJsonPath('code', 'UNAUTHENTICATED');
    }

    /**
     * Without a redirect target, Authenticate resolves route('login') while
     * building the exception. This API has no such route, so a client that does
     * not ask for JSON — curl, a browser address bar, a plain HTTP probe — used
     * to get a 500 with the missing route in the log instead of a 401.
     */
    public function test_unauthenticated_requests_are_401_even_without_a_json_accept_header(): void
    {
        $this->get('/api/auth/me', ['Accept' => 'text/html,application/xhtml+xml'])
            ->assertStatus(401)
            ->assertJsonPath('code', 'UNAUTHENTICATED');
    }

    public function test_me_returns_current_user(): void
    {
        $user = $this->user();

        $this->actingAs($user)->getJson('/api/auth/me')
            ->assertOk()
            ->assertJsonPath('data.role', RoleName::Admin->value);
    }

    public function test_logout_invalidates_session(): void
    {
        $user = $this->user();

        $this->actingAs($user)->postJson('/api/auth/logout')->assertOk();
    }
}
