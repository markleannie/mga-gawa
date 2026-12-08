<?php

namespace Tests\Feature;

use App\Enums\RoleName;
use App\Models\ContainerRecord;
use App\Models\Server;
use Tests\TestCase;

class ContainerAccessTest extends TestCase
{
    public function test_unbound_container_is_not_readable(): void
    {
        $admin = $this->user();
        $server = $this->demoServer();
        $orphan = $this->orphanContainer($server);

        $this->actingAs($admin)->getJson('/api/containers/'.$orphan->id)->assertForbidden();
    }

    public function test_bound_container_is_visible_to_assignee(): void
    {
        $admin = $this->user();
        $developer = $this->user(RoleName::Developer);
        $server = $this->demoServer();
        $application = $this->applicationFor($admin, $server, ['docker_container' => 'mine']);
        $application->assignedUsers()->attach($developer->id);
        $bound = $this->orphanContainer($server, 'mine');
        $bound->application_id = $application->id;
        $bound->save();

        $this->actingAs($developer)->getJson('/api/containers/'.$bound->id)->assertOk();
    }

    public function test_container_index_hides_unassigned_containers_from_developers(): void
    {
        $admin = $this->user();
        $developer = $this->user(RoleName::Developer);
        $server = $this->demoServer();

        $application = $this->applicationFor($admin, $server, ['docker_container' => 'mine']);
        $application->assignedUsers()->attach($developer->id);
        $mine = $this->orphanContainer($server, 'mine');
        $mine->application_id = $application->id;
        $mine->save();
        $this->orphanContainer($server, 'theirs');

        $response = $this->actingAs($developer)->getJson('/api/containers')->assertOk();

        $this->assertSame(['mine'], collect($response->json('data'))->pluck('name')->all());
    }

    public function test_container_index_hides_unbound_containers_from_admins(): void
    {
        $admin = $this->user();
        $server = $this->demoServer();
        $application = $this->applicationFor($admin, $server, ['docker_container' => 'mine']);

        $bound = $this->orphanContainer($server, 'mine');
        $bound->application_id = $application->id;
        $bound->save();
        $this->orphanContainer($server, 'loose');

        $response = $this->actingAs($admin)->getJson('/api/containers')->assertOk();

        $this->assertSame(['mine'], collect($response->json('data'))->pluck('name')->all());
    }

    private function orphanContainer(Server $server, string $name = 'orphan'): ContainerRecord
    {
        return ContainerRecord::query()->create([
            'server_id' => $server->id,
            'application_id' => null,
            'container_id' => 'c-'.$name,
            'name' => $name,
            'status' => 'running',
            'health' => 'unknown',
            'observed_at' => now(),
        ]);
    }
}
