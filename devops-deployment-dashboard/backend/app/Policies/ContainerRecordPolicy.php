<?php

namespace App\Policies;

use App\Models\ContainerRecord;
use App\Models\User;

class ContainerRecordPolicy
{
    public function viewAny(User $user): bool
    {
        return true;
    }

    public function view(User $user, ContainerRecord $container): bool
    {
        $application = $container->application;

        return $application !== null && $user->can('view', $application);
    }
}
