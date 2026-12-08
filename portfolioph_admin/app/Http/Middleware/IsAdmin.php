<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class IsAdmin
{
    public function handle(Request $request, Closure $next): Response
    {
        auth()->shouldUse('web');
        if (! auth()->check() || ! auth()->user()->is_active || auth()->user()->role !== 'admin') {
            return redirect('/admin/login')->with('error', 'Unauthorized access');
        }

        if ((int) $request->session()->get('auth_version', 0) !== (int) auth()->user()->auth_version) {
            auth()->logout();
            $request->session()->invalidate();

            return redirect('/admin/login');
        }

        auth()->user()->update(['last_login_at' => now()]);

        return $next($request);
    }
}
