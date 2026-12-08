<?php

namespace Tests\Unit;

use App\Models\Portfolio;
use App\Models\User;
use App\Policies\PortfolioPolicy;
use PHPUnit\Framework\TestCase;

class ExampleTest extends TestCase
{
    public function test_owner_access_and_admin_moderation_are_distinct(): void
    {
        $owner = new User;
        $owner->id = 1;
        $owner->is_active = true;
        $owner->role = 'user';
        $admin = new User;
        $admin->id = 2;
        $admin->is_active = true;
        $admin->role = 'admin';
        $p = new Portfolio;
        $p->user_id = 1;
        $policy = new PortfolioPolicy;
        $this->assertTrue($policy->view($owner, $p));
        $this->assertFalse($policy->view($admin, $p));
        $this->assertTrue($policy->moderate($admin, $p));
        $this->assertFalse($policy->moderate($owner, $p));
        $owner->is_active = false;
        $this->assertFalse($policy->view($owner, $p));
    }
}
