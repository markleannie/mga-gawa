<?php

namespace App\Services;

use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use Laravel\Fortify\Contracts\TwoFactorAuthenticationProvider;
use Laravel\Fortify\Fortify;

class TwoFactorVerifier
{
    public function verify(User $user, string $code): void
    {
        DB::transaction(function () use ($user, $code) {
            $locked = User::query()->lockForUpdate()->findOrFail($user->id);
            if ($code !== '' && $locked->two_factor_recovery_codes) {
                foreach ($locked->recoveryCodes() as $recovery) {
                    if (hash_equals($recovery, $code)) {
                        $locked->replaceRecoveryCode($recovery);

                        return;
                    }
                }
            }
            if (! preg_match('/^\d{6}$/', $code) || ! $locked->two_factor_secret ||
                ! app(TwoFactorAuthenticationProvider::class)->verify(Fortify::currentEncrypter()->decrypt($locked->two_factor_secret), $code)) {
                throw ValidationException::withMessages(['code' => 'Enter a valid authenticator code or unused recovery code.']);
            }
        });
    }
}
