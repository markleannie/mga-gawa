<?php

namespace App\Http\Controllers;

use App\Http\Requests\UpdatePasswordRequest;
use App\Http\Resources\UserResource;
use App\Services\AuditLogger;
use Illuminate\Support\Facades\Auth;

class ProfileController extends Controller
{
    public function show()
    {
        return $this->ok(new UserResource(request()->user()->load('role')));
    }

    /**
     * Self-service password change.
     *
     * This is a separate endpoint instead of a relaxation of
     * UserPolicy::update, which stays admin-only: allowing a user to update
     * their own record would also let them change their own role.
     */
    public function updatePassword(UpdatePasswordRequest $request, AuditLogger $audit)
    {
        $user = $request->user();
        $user->forceFill(['password' => $request->string('password')])->save();

        // A password change is the standard response to a suspected compromise,
        // so it is worthless unless the attacker's own session dies with it.
        // The session guard is named explicitly: the default guard here is
        // Sanctum's RequestGuard, which has no such method.
        Auth::guard('web')->logoutOtherDevices($request->string('password')->value());

        $audit->record('user.password_changed', $user, $user::class, $user->id);

        return $this->ok(new UserResource($user->fresh()->load('role')), 'Password updated.');
    }
}
