<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Requests\LoginRequest;
use App\Http\Requests\RegisterRequest;
use App\Jobs\SendRecoveryInstructions;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Password;
use Illuminate\Support\Str;

class AuthController
{
    private function session(User $user)
    {
        $token = $user->createToken('mobile', ['*'], now()->addDays(30))->plainTextToken;

        return ['token' => $token, 'user' => ['id' => $user->id, 'name' => $user->name, 'email' => $user->email, 'role' => $user->role]];
    }

    public function login(LoginRequest $request)
    {
        $user = User::where('email', strtolower(trim($request->email)))->first();
        if (! $user || ! Hash::check($request->password, $user->password) || ! $user->is_active) {
            return response()->json(['message' => 'Invalid credentials or inactive account.'], 401);
        }
        if (Hash::needsRehash($user->password)) {
            $user->update(['password' => Hash::make($request->password)]);
        }

        return response()->json($this->session($user));
    }

    public function register(RegisterRequest $request)
    {
        $user = User::create(['name' => $request->name, 'email' => strtolower(trim($request->email)), 'password' => Hash::make($request->password), 'role' => 'user', 'is_active' => true]);

        return response()->json($this->session($user), 201);
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()?->delete();

        return response()->noContent();
    }

    public function changePassword(Request $request)
    {
        $data = $request->validate(['current_password' => 'required|string', 'password' => 'required|string|min:8|max:128|confirmed']);
        abort_unless(Hash::check($data['current_password'], $request->user()->password), 422, 'Current password is incorrect.');
        DB::transaction(function () use ($request, $data) {
            $request->user()->forceFill(['password' => Hash::make($data['password']), 'remember_token' => Str::random(60), 'auth_version' => $request->user()->auth_version + 1])->save();
            $request->user()->tokens()->delete();
        });

        return response()->json(['message' => 'Password changed. Please sign in again.']);
    }

    public function forgotPassword(Request $request)
    {
        $data = $request->validate(['email' => 'required|email']);
        // Queue every valid request identically. User lookup and mail transport
        // happen in the worker, avoiding account-dependent response timing.
        SendRecoveryInstructions::dispatch(strtolower(trim($data['email'])))->onConnection('database')->onQueue('mail');

        return response()->json(['message' => 'If the account exists, recovery instructions have been sent.']);
    }

    public function resetPassword(Request $request)
    {
        $data = $request->validate(['email' => 'required|email', 'token' => 'required|string', 'password' => 'required|string|min:8|max:128|confirmed']);
        $data['email'] = strtolower(trim($data['email']));
        $resetUserId = null;
        $status = DB::transaction(function () use ($data, &$resetUserId) {
            DB::table('password_reset_tokens')->where('email', $data['email'])->lockForUpdate()->first();

            return Password::reset($data, function (User $user, string $password) use (&$resetUserId) {
                $resetUserId = $user->id;
                DB::transaction(function () use ($user, $password) {
                    $user->forceFill(['password' => Hash::make($password), 'remember_token' => Str::random(60), 'auth_version' => $user->auth_version + 1])->save();
                    $user->tokens()->delete();
                });
            });
        });

        return response()->json(['user_id' => $status === Password::PASSWORD_RESET ? $resetUserId : null, 'message' => $status === Password::PASSWORD_RESET ? 'Password reset. Please sign in.' : 'Invalid or expired recovery token.'], $status === Password::PASSWORD_RESET ? 200 : 422);
    }
}
