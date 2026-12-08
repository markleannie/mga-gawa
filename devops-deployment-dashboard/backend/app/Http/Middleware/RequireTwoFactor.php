<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

class RequireTwoFactor
{
    public function handle(Request $request, Closure $next)
    {
        $user = $request->user();
        if (config('devops.require_privileged_mfa') && ($user->isAdmin() || $user->isDeveloper()) &&
            ! $user->hasEnabledTwoFactorAuthentication() && ! $request->is('api/profile', 'api/profile/*', 'api/auth/me', 'api/auth/logout')) {
            abort(403, 'Enable two-factor authentication from your profile before continuing.');
        }

        return $next($request);
    }
}
