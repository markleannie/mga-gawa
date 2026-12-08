<?php

namespace App\Services\Drivers;

use App\Models\Application;
use App\Models\Server;
use App\Services\PathGuard;
use phpseclib3\Crypt\PublicKeyLoader;
use phpseclib3\Net\SSH2;
use RuntimeException;

class RemoteSshDriver implements ServerDriverInterface
{
    public function hostMetrics(Server $server): array
    {
        try {
            $ssh = $this->connect($server);
            $load = $this->exec($ssh, 'cat /proc/loadavg');
            $mem = $this->exec($ssh, 'cat /proc/meminfo');
            $uptime = $this->exec($ssh, 'cat /proc/uptime');
            $stat = $this->exec($ssh, 'cat /proc/stat');
            $disk = $this->exec($ssh, 'df -B1 -P /');
            $ssh->disconnect();

            return [
                'available' => true,
                'cpu_percent' => $this->parseCpu($stat),
                'memory_percent' => $this->parseMemory($mem),
                'disk_percent' => $this->parseDisk($disk),
                'load' => trim(explode(' ', $load)[0] ?? ''),
                'uptime_seconds' => (int) floatval(explode(' ', trim($uptime))[0] ?? 0),
                'reason' => null,
            ];
        } catch (\Throwable $e) {
            report($e);

            return [
                'available' => false,
                'cpu_percent' => null,
                'memory_percent' => null,
                'disk_percent' => null,
                'load' => null,
                'uptime_seconds' => null,
                'reason' => 'Unavailable',
            ];
        }
    }

    public function dockerStatus(Server $server): array
    {
        try {
            $ssh = $this->connect($server);
            $out = $this->exec($ssh, 'docker info --format "{{.ServerVersion}}"');
            $ssh->disconnect();

            return [
                'available' => true,
                'running' => filled(trim($out)),
                'version' => trim($out),
                'reason' => null,
            ];
        } catch (\Throwable $e) {
            report($e);

            return [
                'available' => false,
                'running' => false,
                'reason' => 'Unavailable',
            ];
        }
    }

    public function listContainers(Server $server): array
    {
        $ssh = $this->connect($server);
        $out = $this->exec($ssh, 'docker ps -a --no-trunc --format "{{json .}}"');
        $stats = $this->exec($ssh, 'docker stats --no-stream --format "{{json .}}"');
        $ssh->disconnect();

        $statMap = [];
        foreach ($this->jsonLines($stats) as $row) {
            $statMap[$row['Name'] ?? ''] = $row;
        }

        $containers = [];
        foreach ($this->jsonLines($out) as $row) {
            $name = ltrim((string) ($row['Names'] ?? ''), '/');
            $stat = $statMap[$name] ?? [];
            $state = $row['State'] ?? 'unknown';
            $containers[] = [
                'container_id' => $row['ID'] ?? '',
                'name' => $name,
                'image' => $row['Image'] ?? '',
                'status' => $state,
                'state' => $state,
                'health' => $row['Status'] ?? $state,
                'created' => $this->parseDockerTime($row['CreatedAt'] ?? null),
                'cpu_percent' => $this->parsePercent($stat['CPUPerc'] ?? null),
                'memory_usage_bytes' => $this->parseBytes($this->firstStat($stat['MemUsage'] ?? null)),
                'network_rx_bytes' => null,
                'network_tx_bytes' => null,
            ];
        }

        return $containers;
    }

    private function firstStat(mixed $value): ?string
    {
        if (! is_string($value)) {
            return null;
        }

        return trim(explode('/', $value)[0] ?? '');
    }

    private function parseBytes(?string $value): ?int
    {
        if ($value === null) {
            return null;
        }
        if (! preg_match('/^([0-9]*\.?[0-9]+)\s*([A-Za-z]*)$/', trim($value), $m)) {
            return null;
        }
        $units = [
            '' => 1,
            'B' => 1,
            'kB' => 1000,
            'MB' => 1000000,
            'GB' => 1000000000,
            'TB' => 1000000000000,
            'KiB' => 1024,
            'MiB' => 1048576,
            'GiB' => 1073741824,
            'TiB' => 1099511627776,
        ];
        $unit = $m[2];
        if (! isset($units[$unit])) {
            return null;
        }

        return (int) round(((float) $m[1]) * $units[$unit]);
    }

    private function parseDockerTime(?string $value): ?string
    {
        if (blank($value)) {
            return null;
        }
        $ts = strtotime(trim((string) $value));

        return $ts === false ? null : date('c', $ts);
    }

    public function containerDetails(Server $server, string $containerName): array
    {
        $name = PathGuard::containerName($containerName);
        $ssh = $this->connect($server);
        $inspect = $this->exec($ssh, 'docker inspect '.escapeshellarg($name));
        $ssh->disconnect();
        $data = json_decode($inspect, true);
        if (! is_array($data) || $data === []) {
            throw new RuntimeException('Container inspect failed.');
        }

        return $data[0];
    }

    public function startContainer(Server $server, string $containerName): void
    {
        $this->dockerContainerAction($server, 'start', $containerName);
    }

    public function stopContainer(Server $server, string $containerName): void
    {
        $this->dockerContainerAction($server, 'stop', $containerName);
    }

    public function restartContainer(Server $server, string $containerName): void
    {
        $this->dockerContainerAction($server, 'restart', $containerName);
    }

    public function containerLogs(Server $server, string $containerName, int $tail = 200): string
    {
        $name = PathGuard::containerName($containerName);
        $tail = max(1, min(2000, $tail));
        $ssh = $this->connect($server);
        $out = $this->exec($ssh, 'docker logs --tail '.$tail.' '.escapeshellarg($name));
        $ssh->disconnect();

        return $out;
    }

    public function fetchGit(Server $server, Application $application, string $branch, ?string $sha = null): array
    {
        $path = PathGuard::deploymentPath($application->deployment_path);
        $branch = PathGuard::gitRef($branch);
        if ($sha !== null && ! preg_match('/^[a-f0-9]{40}$/i', $sha)) {
            throw new RuntimeException('Invalid commit SHA.');
        }
        $ssh = $this->connect($server);
        $this->exec($ssh, 'test -d '.escapeshellarg($path.'/.git'));
        $this->exec($ssh, 'git -C '.escapeshellarg($path).' fetch --prune origin');
        $target = $sha ?? 'refs/remotes/origin/'.$branch;
        $this->exec($ssh, 'git -C '.escapeshellarg($path).' checkout --detach '.escapeshellarg($target));
        $actual = trim($this->exec($ssh, 'git -C '.escapeshellarg($path).' rev-parse HEAD'));
        if ($sha !== null && ! hash_equals(strtolower($sha), strtolower($actual))) {
            throw new RuntimeException('Checked-out commit does not match the requested revision.');
        }
        $sha = $actual;
        $message = trim($this->exec($ssh, 'git -C '.escapeshellarg($path).' log -1 --pretty=%s'));
        $author = trim($this->exec($ssh, 'git -C '.escapeshellarg($path).' log -1 --pretty=%an'));
        $ssh->disconnect();

        return ['sha' => $sha, 'message' => $message, 'author' => $author];
    }

    public function runConfiguredTests(Server $server, Application $application): void
    {
        if (blank($application->test_command)) {
            return;
        }

        $allowed = [
            'composer test',
            'php artisan test',
            'npm test',
            'vendor/bin/phpunit',
        ];
        if (! in_array($application->test_command, $allowed, true)) {
            throw new RuntimeException('Test command is not on the allowlist.');
        }

        $path = PathGuard::deploymentPath($application->deployment_path);
        $ssh = $this->connect($server);
        $this->exec($ssh, 'cd '.escapeshellarg($path).' && '.$application->test_command);
        $ssh->disconnect();
    }

    public function composeUp(Server $server, Application $application, string $imageTag): void
    {
        $this->runCompose($server, $application, PathGuard::imageTag($imageTag), false);
    }

    public function restoreImage(Server $server, Application $application, string $imageTag): void
    {
        $this->runCompose($server, $application, PathGuard::imageTag($imageTag), true);
    }

    private function runCompose(Server $server, Application $application, string $imageTag, bool $noBuild): void
    {
        $path = PathGuard::deploymentPath($application->deployment_path);
        $file = PathGuard::composeFile($application->docker_compose_file ?: 'docker-compose.yml');
        $service = PathGuard::containerName((string) $application->docker_container);
        $ssh = $this->connect($server);
        $env = 'IMAGE_TAG='.escapeshellarg($imageTag);
        $build = $noBuild ? '--no-build' : '--build';
        $cmd = $env.' docker compose -f '.escapeshellarg($file).' up -d '.$build.' --remove-orphans '.escapeshellarg($service);
        $this->exec($ssh, 'cd '.escapeshellarg($path).' && '.$cmd);
        $ssh->disconnect();
    }

    private function dockerContainerAction(Server $server, string $action, string $containerName): void
    {
        if (! in_array($action, ['start', 'stop', 'restart'], true)) {
            throw new RuntimeException('Unsupported container action.');
        }
        $name = PathGuard::containerName($containerName);
        $ssh = $this->connect($server);
        $this->exec($ssh, 'docker '.$action.' '.escapeshellarg($name));
        $ssh->disconnect();
    }

    private function connect(Server $server): SSH2
    {
        if (blank($server->ssh_private_key) || blank($server->host_fingerprint)) {
            throw new RuntimeException('SSH key and host fingerprint are required.');
        }

        $ssh = new SSH2($server->host, (int) $server->ssh_port, 20);
        $actual = hash('sha256', (string) $ssh->getServerPublicHostKey());
        $expected = strtolower(str_replace(':', '', (string) $server->host_fingerprint));
        if (! hash_equals($expected, strtolower($actual))) {
            $ssh->disconnect();
            throw new RuntimeException('SSH host fingerprint mismatch.');
        }

        $key = PublicKeyLoader::load((string) $server->ssh_private_key);
        if (! $ssh->login((string) $server->ssh_user, $key)) {
            $ssh->disconnect();
            throw new RuntimeException('SSH authentication failed.');
        }

        return $ssh;
    }

    private function exec(SSH2 $ssh, string $command): string
    {
        $ssh->setTimeout(120);
        $out = $ssh->exec($command);
        $status = $ssh->getExitStatus();

        // getExitStatus() returns false when the status could not be retrieved at
        // all (timeout, dropped channel). Treating that as success silently let
        // failed git and compose commands continue.
        if ($status === false) {
            throw new RuntimeException('Remote command produced no exit status; the connection may have dropped.');
        }

        if ($status !== 0) {
            throw new RuntimeException('Remote command failed with exit status '.$status.'.');
        }

        return is_string($out) ? $out : '';
    }

    /**
     * @return list<array<string, mixed>>
     */
    private function jsonLines(string $raw): array
    {
        $rows = [];
        foreach (preg_split('/\r\n|\r|\n/', trim($raw)) ?: [] as $line) {
            if ($line === '') {
                continue;
            }
            $decoded = json_decode($line, true);
            if (is_array($decoded)) {
                $rows[] = $decoded;
            }
        }

        return $rows;
    }

    private function parsePercent(?string $value): ?float
    {
        if ($value === null) {
            return null;
        }
        $n = rtrim(trim($value), '%');

        return is_numeric($n) ? (float) $n : null;
    }

    private function parseMemory(string $meminfo): ?float
    {
        preg_match('/MemTotal:\s+(\d+)/', $meminfo, $total);
        preg_match('/MemAvailable:\s+(\d+)/', $meminfo, $avail);
        if (! isset($total[1], $avail[1]) || (int) $total[1] === 0) {
            return null;
        }

        return round((1 - ((int) $avail[1] / (int) $total[1])) * 100, 1);
    }

    private function parseDisk(string $df): ?float
    {
        $lines = preg_split('/\r\n|\r|\n/', trim($df)) ?: [];
        if (count($lines) < 2) {
            return null;
        }
        $cols = preg_split('/\s+/', trim($lines[1])) ?: [];
        $use = $cols[4] ?? null;

        return $this->parsePercent(is_string($use) ? $use : null);
    }

    private function parseCpu(string $stat): ?float
    {
        foreach (preg_split('/\r\n|\r|\n/', $stat) ?: [] as $line) {
            if (str_starts_with($line, 'cpu ')) {
                $parts = preg_split('/\s+/', trim($line)) ?: [];
                $vals = array_map('intval', array_slice($parts, 1));
                $idle = ($vals[3] ?? 0) + ($vals[4] ?? 0);
                $total = array_sum($vals);
                if ($total === 0) {
                    return null;
                }

                return round((1 - ($idle / $total)) * 100, 1);
            }
        }

        return null;
    }
}
