import { ErrorState, MetricCard, PageHeader, StatusBadge, metricOrUnavailable } from '../components/ui';
import { useFetch } from '../hooks/useFetch';
import { formatRelative } from '../utils/format';

interface HealthRow {
  application: { id: number; name: string; is_demo: boolean };
  health: { status: string; http_status: number | null; latency_ms: number | null; failure_reason?: string | null; checked_at?: string | null };
}

interface MetricRow {
  id: number;
  name: string;
  is_demo: boolean;
  metrics: { available?: boolean; cpu_percent?: number | null; memory_percent?: number | null; disk_percent?: number | null; load?: string | null };
  docker: { available?: boolean; running?: boolean; reason?: string };
}

export function MonitoringPage() {
  const health = useFetch<HealthRow[]>('/api/health');
  const metrics = useFetch<MetricRow[]>('/api/metrics');

  if (health.loading || metrics.loading) {
    return <div className="text-slate-400">Collecting health and host metrics…</div>;
  }
  if (health.error) {
    return <ErrorState message={health.error} onRetry={health.reload} />;
  }
  if (metrics.error) {
    return <ErrorState message={metrics.error} onRetry={metrics.reload} />;
  }

  return (
    <div>
      <PageHeader title="Monitoring" subtitle="HTTP health checks and host metrics from registered drivers." />
      <div className="space-y-4">
        {(metrics.data ?? []).map((server) => (
          <section key={server.id}>
            <h2 className="mb-2 text-sm uppercase tracking-wide text-slate-400">{server.name}</h2>
            <div className="grid gap-3 sm:grid-cols-4">
              <MetricCard label="CPU" value={server.metrics.available ? metricOrUnavailable(server.metrics.cpu_percent, '%') : 'Unavailable'} />
              <MetricCard label="Memory" value={server.metrics.available ? metricOrUnavailable(server.metrics.memory_percent, '%') : 'Unavailable'} />
              <MetricCard label="Disk" value={server.metrics.available ? metricOrUnavailable(server.metrics.disk_percent, '%') : 'Unavailable'} />
              <MetricCard label="Docker" value={server.docker.available ? (server.docker.running ? 'Reachable' : 'Not running') : 'Unavailable'} />
            </div>
          </section>
        ))}
      </div>
      <div className="mt-8 overflow-x-auto rounded-lg border border-line">
        <table className="w-full text-left text-sm">
          <thead className="bg-white/5 text-slate-400">
            <tr>
              <th className="px-3 py-2">Application</th>
              <th className="px-3 py-2">Status</th>
              <th className="px-3 py-2">HTTP</th>
              <th className="px-3 py-2">Latency</th>
              <th className="px-3 py-2">Last check</th>
            </tr>
          </thead>
          <tbody>
            {(health.data ?? []).map((row) => (
              <tr key={row.application.id} className="border-t border-line">
                <td className="px-3 py-2">{row.application.name}</td>
                <td className="px-3 py-2">
                  <StatusBadge status={row.health.status} />
                </td>
                <td className="px-3 py-2">{row.health.http_status ?? '—'}</td>
                <td className="px-3 py-2">{row.health.latency_ms == null ? 'Unavailable' : `${row.health.latency_ms} ms`}</td>
                <td className="px-3 py-2">{formatRelative(row.health.checked_at)}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
