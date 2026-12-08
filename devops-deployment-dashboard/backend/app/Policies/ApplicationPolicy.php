<?php

namespace App\Policies;

use App\Models\Application;
use App\Models\User;

class ApplicationPolicy
{
    public function viewAny(User $user): bool
    {
        return true;
    }

    public function view(User $user, Application $application): bool
    {
        return $user->isAdmin() || $user->isViewer() || $user->assignedTo($application);
    }

    public function create(User $user): bool
    {
        return $user->isAdmin();
    }

    public function update(User $user, Application $application): bool
    {
        return $user->isAdmin();
    }

    public function delete(User $user, Application $application): bool
    {
        return $user->isAdmin();
    }

    public function deploy(User $user, Application $application): bool
    {
        return $user->isAdmin() || ($user->isDeveloper() && $user->assignedTo($application));
    }

    public function restart(User $user, Application $application): bool
    {
        return $this->deploy($user, $application);
    }

    public function start(User $user, Application $application): bool
    {
        return $this->deploy($user, $application);
    }

    public function stop(User $user, Application $application): bool
    {
        return $this->deploy($user, $application);
    }

    public function rollback(User $user, Application $application): bool
    {
        return $this->deploy($user, $application);
    }
}
