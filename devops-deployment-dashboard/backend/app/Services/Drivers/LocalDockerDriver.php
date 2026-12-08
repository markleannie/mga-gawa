<?php

namespace App\Services\Drivers;

use App\Models\Application;
use App\Models\Server;
use App\Services\PathGuard;
use RuntimeException;

class LocalDockerDriver implements ServerDriverInterface
{
    public function hostMetrics(Server $server): array
    {
        if (! is_readable('/proc/meminfo') || ! is_readable('/proc/stat')) {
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

        $mem = (string) file_get_contents('/proc/meminfo');
        $stat = (string) file_get_contents('/proc/stat');
        $uptime = is_readable('/proc/uptime') ? (string) file_get_contents('/proc/uptime') : '0';
        $load = function_exists('sys_getloadavg') ? sys_getloadavg() : [null];
        $diskTotal = @disk_total_space('/');
        $diskFree = @disk_free_space('/');

        preg_match('/MemTotal:\s+(\d+)/', $mem, $total);
        preg_match('/MemAvailable:\s+(\d+)/', $mem, $avail);
        $memory = null;
        if (isset($total[1], $avail[1]) && (int) $total[1] > 0) {
            $memory = round((1 - ((int) $avail[1] / (int) $total[1])) * 100, 1);
        }

        $disk = null;
        if ($diskTotal && $diskFree !== false) {
            $disk = round((1 - ($diskFree / $diskTotal)) * 100, 1);
        }

        return [
            'available' => true,
            'cpu_percent' => $this->cpuFromStat($stat),
            'memory_percent' => $memory,
            'disk_percent' => $disk,
            'load' => is_array($load) && isset($load[0]) ? (string) $load[0] : null,
            'uptime_seconds' => (int) floatval(explode(' ', $uptime)[0] ?? 0),
            'reason' => null,
        ];
    }

    public function dockerStatus(Server $server): array
    {
        $info = $this->engineRequest('GET', '/info');
        if ($info === null) {
            return ['available' => false, 'running' => false, 'reason' => 'Unavailable'];
        }

        return [
            'available' => true,
            'running' => true,
            'version' => $info['ServerVersion'] ?? null,
            'reason' => null,
        ];
    }

    public function listContainers(Server $server): array
    {
        $list = $this->engineRequest('GET', '/containers/json?all=true');
        if (! is_array($list)) {
            return [];
        }

        $rows = [];
        foreach ($list as $item) {
            $name = ltrim((string) (($item['Names'][0] ?? '')), '/');
            $stats = $this->engineRequest('GET', '/containers/'.rawurlencode((string) $item['Id']).'/stats?stream=false');
            $cpu = null;
            $mem = null;
            $rx = null;
            $tx = null;
            if (is_array($stats)) {
                $cpu = $this->cpuFromDockerStats($stats);
                $mem = $stats['memory_stats']['usage'] ?? null;
                $rx = $stats['networks']['eth0']['rx_bytes'] ?? null;
                $tx = $stats['networks']['eth0']['tx_bytes'] ?? null;
            }
            $health = $item['Status'] ?? 'unknown';
            $rows[] = [
                'container_id' => $item['Id'] ?? '',
                'name' => $name,
                'image' => $item['Image'] ?? '',
                'status' => $item['State'] ?? 'unknown',
                'state' => $item['State'] ?? 'unknown',
                'health' => $health,
                'created' => isset($item['Created']) ? date('c', (int) $item['Created']) : null,
                'cpu_percent' => $cpu,
                'memory_usage_bytes' => $mem,
                'network_rx_bytes' => $rx,
                'network_tx_bytes' => $tx,
            ];
        }

        return $rows;
    }

    public function containerDetails(Server $server, string $containerName): array
    {
        $name = PathGuard::containerName($containerName);
        $data = $this->engineRequest('GET', '/containers/'.rawurlencode($name).'/json');
        if (! is_array($data)) {
            throw new RuntimeException('Container inspect failed.');
        }

        return $data;
    }

    public function startContainer(Server $server, string $containerName): void
    {
        $this->mutateContainer($containerName, 'start');
    }

    public function stopContainer(Server $server, string $containerName): void
    {
        $this->mutateContainer($containerName, 'stop');
    }

    public function restartContainer(Server $server, string $containerName): void
    {
        $this->mutateContainer($containerName, 'restart');
    }

    public function containerLogs(Server $server, string $containerName, int $tail = 200): string
    {
        $name = PathGuard::containerName($containerName);
        $tail = max(1, min(2000, $tail));
        $raw = $this->engineRaw('GET', '/containers/'.rawurlencode($name).'/logs?stdout=1&stderr=1&tail='.$tail);
        if ($raw === null) {
            return '';
        }

        return $this->demuxDockerLogs($raw);
    }

    public function fetchGit(Server $server, Application $application, string $branch, ?string $sha = null): array
    {
        throw new RuntimeException('Git fetch on the local Docker driver must run on a registered SSH host.');
    }

    public function runConfiguredTests(Server $server, Application $application): void
    {
        throw new RuntimeException('Remote tests require an SSH-managed server.');
    }

    public function composeUp(Server $server, Application $application, string $imageTag): void
    {
        throw new RuntimeException('Compose deploy requires an SSH-managed server.');
    }

    public function restoreImage(Server $server, Application $application, string $imageTag): void
    {
        throw new RuntimeException('Image restore requires an SSH-managed server.');
    }

    private function mutateContainer(string $containerName, string $action): void
    {
        if (! in_array($action, ['start', 'stop', 'restart'], true)) {
            throw new RuntimeException('Unsupported container action.');
        }
        $name = PathGuard::containerName($containerName);
        $ok = $this->engineRequest('POST', '/containers/'.rawurlencode($name).'/'.$action);
        if ($ok === false) {
            throw new RuntimeException('Docker engine request failed.');
        }
    }

    private function engineRequest(string $method, string $path): mixed
    {
        $raw = $this->engineRaw($method, $path);
        if ($raw === null) {
            return null;
        }
        if ($raw === '') {
            return [];
        }

        return json_decode($raw, true);
    }

    private function engineRaw(string $method, string $path): ?string
    {
        $socket = (string) config('devops.docker_socket', '/var/run/docker.sock');
        if (! file_exists($socket)) {
            return null;
        }

        $ch = curl_init('http://localhost'.$path);
        if ($ch === false) {
            return null;
        }
        curl_setopt_array($ch, [
            CURLOPT_CUSTOMREQUEST => $method,
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_UNIX_SOCKET_PATH => $socket,
            CURLOPT_TIMEOUT => 15,
            CURLOPT_HTTPHEADER => ['Content-Type: application/json'],
        ]);
        $body = curl_exec($ch);
        $status = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        curl_close($ch);
        if (! is_string($body) || $status >= 400) {
            return null;
        }

        return $body;
    }

    private function demuxDockerLogs(string $raw): string
    {
        if ($raw === '' || ord($raw[0]) > 2) {
            return $raw;
        }
        $out = '';
        $offset = 0;
        $len = strlen($raw);
        while ($offset + 8 <= $len) {
            $size = unpack('N', substr($raw, $offset + 4, 4))[1] ?? 0;
            $offset += 8;
            $out .= substr($raw, $offset, $size);
            $offset += $size;
        }

        return $out;
    }

    private function cpuFromStat(string $stat): ?float
    {
        foreach (preg_split('/\r\n|\r|\n/', $stat) ?: [] as $line) {
            if (str_starts_with($line, 'cpu ')) {
                $parts = preg_split('/\s+/', trim($line)) ?: [];
                $vals = array_map('intval', array_slice($parts, 1));
                $idle = ($vals[3] ?? 0) + ($vals[4] ?? 0);
                $total = array_sum($vals);

                return $total ? round((1 - ($idle / $total)) * 100, 1) : null;
            }
        }

        return null;
    }

    private function cpuFromDockerStats(array $stats): ?float
    {
        $cpuDelta = ($stats['cpu_stats']['cpu_usage']['total_usage'] ?? 0)
            - ($stats['precpu_stats']['cpu_usage']['total_usage'] ?? 0);
        $sysDelta = ($stats['cpu_stats']['system_cpu_usage'] ?? 0)
            - ($stats['precpu_stats']['system_cpu_usage'] ?? 0);
        $cpus = $stats['cpu_stats']['online_cpus'] ?? 1;
        if ($sysDelta <= 0) {
            return null;
        }

        return round(($cpuDelta / $sysDelta) * $cpus * 100, 1);
    }
}
