<?php

namespace Tests\Unit;

use App\Services\PathGuard;
use InvalidArgumentException;
use Tests\TestCase;

class PathGuardTest extends TestCase
{
    public function test_rejects_path_traversal(): void
    {
        $this->expectException(InvalidArgumentException::class);
        PathGuard::deploymentPath('/opt/apps/../etc/passwd');
    }

    public function test_rejects_arbitrary_container_names(): void
    {
        $this->expectException(InvalidArgumentException::class);
        PathGuard::containerName('name; rm -rf /');
    }

    public function test_accepts_safe_compose_filename(): void
    {
        $this->assertSame('docker-compose.yml', PathGuard::composeFile('docker-compose.yml'));
    }

    public function test_rejects_git_ref_with_parent_traversal(): void
    {
        $this->expectException(InvalidArgumentException::class);
        PathGuard::gitRef('main/../../etc');
    }

    public function test_strips_a_single_tag_from_image_repository(): void
    {
        $this->assertSame('app', PathGuard::imageRepository('app:v1'));
    }

    public function test_strips_compounded_tags_from_image_repository(): void
    {
        $this->assertSame('app', PathGuard::imageRepository('app:aaa:bbb'));
    }

    public function test_preserves_registry_port_in_image_repository(): void
    {
        $this->assertSame('registry:5000/app', PathGuard::imageRepository('registry:5000/app'));
        $this->assertSame('registry:5000/app', PathGuard::imageRepository('registry:5000/app:v1'));
    }

    public function test_rejects_compounded_image_tag(): void
    {
        $this->expectException(InvalidArgumentException::class);
        PathGuard::imageTag('app:aaa:bbb');
    }

    public function test_build_image_tag_never_compounds(): void
    {
        $this->assertSame('app:abc123', PathGuard::buildImageTag('app', 'abc123'));
        $this->assertSame('app:abc123', PathGuard::buildImageTag('app:old', 'abc123'));
        $this->assertSame('app:abc123', PathGuard::buildImageTag('app:aaa:bbb', 'abc123'));
        $this->assertSame('registry:5000/app:abc123', PathGuard::buildImageTag('registry:5000/app', 'abc123'));
    }
}
