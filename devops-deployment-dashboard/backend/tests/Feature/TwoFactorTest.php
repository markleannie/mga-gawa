<?php

namespace Tests\Feature;

use Laravel\Fortify\Fortify;
use PragmaRX\Google2FA\Google2FA;
use Tests\TestCase;

class TwoFactorTest extends TestCase
{
    public function test_enrollment_requires_password_and_confirmation_and_keeps_secrets_hidden(): void
    {
        $user = $this->user();
        $user->update(['password' => 'CorrectPassw0rd!']);
        $this->actingAs($user)->postJson('/api/profile/two-factor', ['password' => 'wrong'])->assertUnprocessable();
        $response = $this->postJson('/api/profile/two-factor', ['password' => 'CorrectPassw0rd!'])->assertOk();
        $this->assertFalse($user->fresh()->hasEnabledTwoFactorAuthentication());
        $secret = $response->json('data.secret');
        $this->assertNotSame($secret, $user->fresh()->two_factor_secret);
        $code = app(Google2FA::class)->getCurrentOtp($secret);
        $this->postJson('/api/profile/two-factor/confirm', ['password' => 'CorrectPassw0rd!', 'code' => $code])
            ->assertOk()->assertJsonCount(8, 'data.recovery_codes');
        $this->assertTrue($user->fresh()->hasEnabledTwoFactorAuthentication());
        $this->getJson('/api/profile')->assertJsonMissingPath('data.two_factor_secret')->assertJsonMissingPath('data.two_factor_recovery_codes');
        $this->assertArrayNotHasKey('two_factor_secret', $user->fresh()->toArray());
        $this->deleteJson('/api/profile/two-factor', ['password' => 'CorrectPassw0rd!', 'code' => 'invalid'])->assertUnprocessable();
        $this->deleteJson('/api/profile/two-factor', ['password' => 'CorrectPassw0rd!', 'code' => $user->fresh()->recoveryCodes()[0]])->assertOk();
        $this->assertFalse($user->fresh()->hasEnabledTwoFactorAuthentication());
    }

    public function test_login_requires_second_factor_and_recovery_codes_are_single_use(): void
    {
        $user = $this->user();
        $user->forceFill([
            'password' => 'CorrectPassw0rd!',
            'two_factor_secret' => Fortify::currentEncrypter()->encrypt(app(Google2FA::class)->generateSecretKey()),
            'two_factor_recovery_codes' => Fortify::currentEncrypter()->encrypt(json_encode(['recovery-code'])),
            'two_factor_confirmed_at' => now(),
        ])->save();
        $body = ['email' => $user->email, 'password' => 'CorrectPassw0rd!'];
        $this->postJson('/api/auth/login', $body)->assertUnprocessable();
        $this->getJson('/api/auth/me')->assertUnauthorized();
        $this->postJson('/api/auth/login', $body + ['code' => 'recovery-code'])->assertOk();
        $this->postJson('/api/auth/logout')->assertOk();
        $this->postJson('/api/auth/login', $body + ['code' => 'recovery-code'])->assertUnprocessable();
    }

    public function test_privileged_enrollment_gate_keeps_profile_accessible_and_registration_closed(): void
    {
        config(['devops.require_privileged_mfa' => true]);
        $this->actingAs($this->user())->getJson('/api/dashboard')->assertForbidden();
        $this->getJson('/api/profile')->assertOk();
        $this->postJson('/register')->assertNotFound();
    }
}
