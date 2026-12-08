<?php

namespace App\Http\Controllers;

use App\Models\User;
use App\Services\AuditLogger;
use App\Services\TwoFactorVerifier;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use Laravel\Fortify\Actions\ConfirmTwoFactorAuthentication;
use Laravel\Fortify\Actions\DisableTwoFactorAuthentication;
use Laravel\Fortify\Actions\EnableTwoFactorAuthentication;
use Laravel\Fortify\Actions\GenerateNewRecoveryCodes;
use Laravel\Fortify\Fortify;

class TwoFactorController extends Controller
{
    public function enable(Request $request, EnableTwoFactorAuthentication $enable)
    {
        $request->validate(['password' => ['required', 'current_password:web']]);

        return DB::transaction(function () use ($request, $enable) {
            $user = User::query()->lockForUpdate()->findOrFail($request->user()->id);
            if ($user->hasEnabledTwoFactorAuthentication()) {
                throw ValidationException::withMessages(['code' => 'Two-factor authentication is already enabled.']);
            }
            $enable($user);

            return $this->ok(['secret' => Fortify::currentEncrypter()->decrypt($user->two_factor_secret)]);
        });
    }

    public function confirm(Request $request, ConfirmTwoFactorAuthentication $confirm, AuditLogger $audit)
    {
        $request->validate(['password' => ['required', 'current_password:web'], 'code' => ['required', 'string', 'size:6']]);

        return DB::transaction(function () use ($request, $confirm, $audit) {
            $user = User::query()->lockForUpdate()->findOrFail($request->user()->id);
            if ($user->hasEnabledTwoFactorAuthentication()) {
                throw ValidationException::withMessages(['code' => 'Two-factor authentication is already confirmed.']);
            }
            $confirm($user, $request->input('code'));
            $audit->record('auth.two_factor_enabled', $user, User::class, $user->id);

            return $this->ok(['recovery_codes' => $user->recoveryCodes()]);
        });
    }

    public function disable(Request $request, DisableTwoFactorAuthentication $disable, TwoFactorVerifier $verifier, AuditLogger $audit)
    {
        $request->validate(['password' => ['required', 'current_password:web'], 'code' => ['nullable', 'string', 'max:100']]);

        return DB::transaction(function () use ($request, $disable, $verifier, $audit) {
            $user = User::query()->lockForUpdate()->findOrFail($request->user()->id);
            if ($user->hasEnabledTwoFactorAuthentication()) {
                $verifier->verify($user, (string) $request->input('code', ''));
            }
            $disable($user);
            $audit->record('auth.two_factor_disabled', $user, User::class, $user->id);

            return $this->ok(null, 'Two-factor authentication disabled.');
        });
    }

    public function regenerate(Request $request, GenerateNewRecoveryCodes $generate, TwoFactorVerifier $verifier)
    {
        $request->validate(['password' => ['required', 'current_password:web'], 'code' => ['required', 'string', 'max:100']]);

        return DB::transaction(function () use ($request, $generate, $verifier) {
            $user = User::query()->lockForUpdate()->findOrFail($request->user()->id);
            abort_unless($user->hasEnabledTwoFactorAuthentication(), 422, 'Enable two-factor authentication first.');
            $verifier->verify($user, $request->input('code'));
            $generate($user);

            return $this->ok(['recovery_codes' => $user->recoveryCodes()]);
        });
    }
}
