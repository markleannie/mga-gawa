<?php

namespace App\Http\Controllers;

use App\Enums\RoleName;
use App\Http\Requests\StoreUserRequest;
use App\Http\Resources\UserResource;
use App\Models\Role;
use App\Models\User;
use App\Services\AuditLogger;
use App\Support\PasswordPolicy;
use Illuminate\Http\Request;

class UserController extends Controller
{
    public function index()
    {
        $this->authorize('viewAny', User::class);

        return $this->ok(UserResource::collection(User::query()->with('role')->orderBy('name')->paginate(20))->response()->getData(true));
    }

    public function store(StoreUserRequest $request, AuditLogger $audit)
    {
        $role = Role::query()->where('name', $request->string('role'))->firstOrFail();
        $user = User::query()->create([
            'name' => $request->string('name'),
            'email' => $request->string('email'),
            'password' => $request->string('password'),
            'role_id' => $role->id,
        ]);
        $audit->record('user.created', $request->user(), User::class, $user->id);

        return $this->ok(new UserResource($user->load('role')), 'User created.', 201);
    }

    /**
     * Number of administrators other than $user.
     *
     * Counting is required, not `min('id')`: with two admins, deleting the
     * lower-id one must still succeed, and picking an arbitrary representative
     * blocked exactly that case while letting the other admin through.
     */
    private function otherAdminCount(User $user): int
    {
        $adminRoleId = Role::query()->where('name', RoleName::Admin)->value('id');

        if ($adminRoleId === null) {
            return 0;
        }

        return User::query()
            ->where('role_id', $adminRoleId)
            ->whereKeyNot($user->id)
            ->count();
    }

    public function update(Request $request, User $user, AuditLogger $audit)
    {
        $this->authorize('update', $user);
        $data = $request->validate([
            'name' => ['sometimes', 'string', 'max:120'],
            'email' => ['sometimes', 'email', 'unique:users,email,'.$user->id],
            'password' => ['nullable', 'string', ...PasswordPolicy::rules()],
            'role' => ['sometimes', 'in:admin,developer,viewer'],
        ]);
        $roleChanged = isset($data['role']);

        if ($roleChanged) {
            $role = Role::query()->where('name', $data['role'])->first();
            if (! $role) {
                return $this->fail('Selected role does not exist.', 'VALIDATION_ERROR', 422);
            }

            // value('id') returned null for a missing role, producing a NOT NULL
            // violation. Guard it explicitly and refuse to orphan the last admin.
            if (! $role->isNamed(RoleName::Admin) && $user->isAdmin() && $this->otherAdminCount($user) === 0) {
                return $this->fail('The last administrator cannot be demoted.', 'LAST_ADMIN', 422);
            }

            $data['role_id'] = $role->id;
            unset($data['role']);
        }

        if (blank($data['password'] ?? null)) {
            unset($data['password']);
        }

        $user->update($data);

        if ($roleChanged) {
            $audit->record('user.permission_changed', $request->user(), User::class, $user->id);
        }

        return $this->ok(new UserResource($user->fresh()->load('role')));
    }

    public function destroy(Request $request, User $user, AuditLogger $audit)
    {
        $this->authorize('delete', $user);

        // Policy already blocks self-deletion, so reaching here with no other
        // admin means the caller is about to remove the only remaining one.
        if ($user->isAdmin() && $this->otherAdminCount($user) === 0) {
            return $this->fail('The last administrator cannot be removed.', 'LAST_ADMIN', 422);
        }

        $user->delete();
        $audit->record('user.deleted', $request->user(), User::class, $user->id);

        return $this->ok(null, 'User deleted.');
    }
}
