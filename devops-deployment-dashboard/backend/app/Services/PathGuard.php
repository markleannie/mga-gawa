<?php

namespace App\Services;

use InvalidArgumentException;

class PathGuard
{
    public static function deploymentPath(string $path): string
    {
        $root = rtrim((string) config('devops.deploy_root', '/opt/apps'), '/');
        $normalized = self::normalize($path);

        if ($normalized !== $root && ! str_starts_with($normalized, $root.'/')) {
            throw new InvalidArgumentException('Deployment path is outside the configured deploy root.');
        }

        return $normalized;
    }

    public static function composeFile(string $file): string
    {
        $base = basename($file);
        if (! preg_match('/^[A-Za-z0-9._-]+\.ya?ml$/', $base)) {
            throw new InvalidArgumentException('Invalid compose file name.');
        }

        return $base;
    }

    public static function containerName(string $name): string
    {
        if (! preg_match('/^[A-Za-z0-9][A-Za-z0-9_.-]{0,126}$/', $name)) {
            throw new InvalidArgumentException('Invalid container name.');
        }

        return $name;
    }

    public static function gitRef(string $ref): string
    {
        if (! preg_match('/^[A-Za-z0-9._\/-]{1,200}$/', $ref) || str_contains($ref, '..')) {
            throw new InvalidArgumentException('Invalid git ref.');
        }

        return $ref;
    }

    /**
     * Validate a single "repository[:tag]" reference. Only the final path segment
     * may carry a tag, so more than one colon there means a tag was appended to an
     * already-tagged reference -- something Docker rejects.
     */
    public static function imageTag(string $tag): string
    {
        if (! preg_match('/^[A-Za-z0-9][A-Za-z0-9._\/:@-]{0,200}$/', $tag)) {
            throw new InvalidArgumentException('Invalid image tag.');
        }

        $segments = explode('/', $tag);

        if (substr_count((string) end($segments), ':') > 1) {
            throw new InvalidArgumentException('Invalid image tag.');
        }

        return $tag;
    }

    /**
     * Strip the tag from a reference, returning the bare repository. A registry
     * port such as "registry:5000/app" is preserved; "app:aaa:bbb" collapses to
     * "app" so a compounding tag can be repaired.
     */
    public static function imageRepository(string $reference): string
    {
        $reference = trim($reference);

        if ($reference === '') {
            throw new InvalidArgumentException('Invalid image repository.');
        }

        while (true) {
            $segments = explode('/', $reference);
            $last = (string) end($segments);
            $colon = strrpos($last, ':');

            if ($colon === false || $colon === 0) {
                return $reference;
            }

            $tail = substr($last, $colon + 1);

            // A trailing ":5000" on a non-final segment is a registry port.
            if (ctype_digit($tail) && count($segments) > 1) {
                return $reference;
            }

            $reference = substr($reference, 0, strlen($reference) - strlen($tail) - 1);

            if ($reference === '') {
                throw new InvalidArgumentException('Invalid image repository.');
            }
        }
    }

    /**
     * Build a fully qualified "repository:tag" reference for one deployment. The
     * repository is normalised first so an already-tagged value cannot compound.
     */
    public static function buildImageTag(string $repository, string $tag): string
    {
        return self::imageTag(self::imageRepository($repository).':'.$tag);
    }

    private static function normalize(string $path): string
    {
        $path = str_replace('\\', '/', $path);
        if (str_contains($path, "\0") || str_contains($path, '..')) {
            throw new InvalidArgumentException('Invalid path.');
        }

        $parts = [];
        foreach (explode('/', $path) as $segment) {
            if ($segment === '' || $segment === '.') {
                continue;
            }
            $parts[] = $segment;
        }

        return '/'.implode('/', $parts);
    }
}
