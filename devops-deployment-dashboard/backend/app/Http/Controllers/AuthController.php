<?php

namespace App\Http\Controllers;

use App\Http\Requests\LoginRequest;
use App\Http\Resources\UserResource;
use App\Models\User;
use App\Services\AuditLogger;
use App\Services\TwoFactorVerifier;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    public function login(LoginRequest $request, AuditLogger $audit)
    {
        $user = User::query()->where('email', $request->string('email'))->first();

        if (! $user || ! Hash::check($request->string('password'), $user->password)) {
            $audit->record('auth.login_failed', null, User::class, $user?->id);
            throw ValidationException::withMessages([
                'email' => 'These credentials do not match our records.',
            ]);
        }

        if ($user->hasEnabledTwoFactorAuthentication()) {
            app(TwoFactorVerifier::class)->verify($user, (string) $request->input('code', ''));
        }

        Auth::login($user);
        $request->session()->regenerate();
        $audit->record('auth.login', $user, User::class, $user->id);

        return $this->ok(new UserResource($user->load('role')), 'Authenticated.');
    }

    public function logout(Request $request, AuditLogger $audit)
    {
        $user = $request->user();
        Auth::guard('web')->logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();
        $audit->record('auth.logout', $user, User::class, $user?->id);

        return $this->ok(null, 'Logged out.');
    }

    public function me(Request $request)
    {
        return $this->ok(new UserResource($request->user()->load('role')));
    }
}
