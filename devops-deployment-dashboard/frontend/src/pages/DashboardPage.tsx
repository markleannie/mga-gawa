import { Link } from 'react-router-dom';
import { DemoTag, EmptyState, ErrorState, MetricCard, PageHeader, StatusBadge, metricOrUnavailable } from '../components/ui';
import { useFetch } from '../hooks/useFetch';
import type { Application, Deployment } from '../types';

interface DashboardData {
  overview: {
    applications: number;
    running_containers: number;
    deployments_today: number;
    failed_deployments: number;
    healthy_applications: number;
    unhealthy_applications: number;
  };
  // Optional so a response from an older API still renders.
  warnings?: { code: string; message: string; count: number; oldest_seconds: number }[];
  server: {
    name: string;
    is_demo: boolean;
    metrics: {
      available?: boolean;
      cpu_percent?: number | null;
      memory_percent?: number | null;
      disk_percent?: number | null;
      load?: string | null;
      uptime_seconds?: number | null;
      reason?: string;
      docker?: { available?: boolean; running?: boolean; reason?: string };
    };
  } | null;
  applications: Application[];
  recent_deployments: Deployment[];
}

export function DashboardPage() {
  const { data, error, loading, reload } = useFetch<DashboardData>('/api/dashboard');

  if (loading) {
    return <div className="text-slate-400">Loading live dashboard…</div>;
  }
  if (error) {
    return <ErrorState message={error} onRetry={reload} />;
  }
  if (!data) {
    return <EmptyState title="No dashboard data" body="The API returned an empty payload." />;
  }

  const metrics = data.server?.metrics;
  const unavailable = !metrics?.available;

  return (
    <div>
      <PageHeader title="Overview" subtitle="Values come from the API, health checks, and registered hosts — never from hardcoded gauges." />
      {data.warnings?.map((warning) => (
        <div
          key={warning.code}
          role="status"
          className="mb-4 rounded-lg border border-amber-500/40 bg-amber-500/10 p-4 text-sm text-amber-100"
        >
          {warning.message}
        </div>
      ))}
      <div className="grid gap-3 sm:grid-cols-2 xl:grid-cols-3">
        <MetricCard label="Applications" value={data.overview.applications} />
        <MetricCard label="Running containers" value={data.overview.running_containers} hint="From last observed Docker snapshots" />
        <MetricCard label="Deployments today" value={data.overview.deployments_today} />
        <MetricCard label="Failed deployments" value={data.overview.failed_deployments} />
        <MetricCard label="Healthy applications" value={data.overview.healthy_applications} />
        <MetricCard label="Unhealthy applications" value={data.overview.unhealthy_applications} />
      </div>

      <h2 className="mt-8 mb-3 text-sm uppercase tracking-wide text-slate-400">
        Server {data.server ? <DemoTag show={data.server.is_demo} /> : null}
      </h2>
      <div className="grid gap-3 sm:grid-cols-2 xl:grid-cols-3">
        <MetricCard label="CPU usage" value={unavailable ? 'Unavailable' : metricOrUnavailable(metrics?.cpu_percent, '%')} />
        <MetricCard label="Memory usage" value={unavailable ? 'Unavailable' : metricOrUnavailable(metrics?.memory_percent, '%')} />
        <MetricCard label="Disk usage" value={unavailable ? 'Unavailable' : metricOrUnavailable(metrics?.disk_percent, '%')} />
        <MetricCard label="Load" value={unavailable ? 'Unavailable' : metricOrUnavailable(metrics?.load)} />
        <MetricCard label="Uptime" value={unavailable ? 'Unavailable' : metricOrUnavailable(metrics?.uptime_seconds, 's')} />
        <MetricCard
          label="Docker status"
          value={metrics?.docker?.available ? (metrics.docker.running ? 'Reachable' : 'Not running') : 'Unavailable'}
        />
      </div>

      <div className="mt-8 grid gap-6 xl:grid-cols-2">
        <section>
          <h2 className="mb-3 text-sm uppercase tracking-wide text-slate-400">Applications</h2>
          {data.applications.length === 0 ? (
            <EmptyState title="No applications" body="Register an application to start collecting health and deploy data." />
          ) : (
            <div className="overflow-x-auto rounded-lg border border-line">
              <table className="w-full text-left text-sm">
                <thead className="bg-white/5 text-slate-400">
                  <tr>
                    <th className="px-3 py-2">Application</th>
                    <th className="px-3 py-2">Env</th>
                    <th className="px-3 py-2">Version</th>
                    <th className="px-3 py-2">Health</th>
                  </tr>
                </thead>
                <tbody>
                  {data.applications.map((app) => (
                    <tr key={app.id} className="border-t border-line">
                      <td className="px-3 py-2">
                        <Link className="text-sky-300" to={`/applications/${app.id}`}>
                          {app.name}
                        </Link>
                        <DemoTag show={app.is_demo} />
                      </td>
                      <td className="px-3 py-2">{app.environment}</td>
                      <td className="px-3 py-2 font-mono">{app.current_version ?? '—'}</td>
                      <td className="px-3 py-2">
                        <StatusBadge status={app.latest_health?.status ?? app.status} />
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </section>
        <section>
          <h2 className="mb-3 text-sm uppercase tracking-wide text-slate-400">Recent deployments</h2>
          {data.recent_deployments.length === 0 ? (
            <EmptyState title="No deployments yet" body="Trigger a deploy or wait for a verified GitHub webhook." />
          ) : (
            <div className="overflow-x-auto rounded-lg border border-line">
              <table className="w-full text-left text-sm">
                <thead className="bg-white/5 text-slate-400">
                  <tr>
                    <th className="px-3 py-2">Application</th>
                    <th className="px-3 py-2">Version</th>
                    <th className="px-3 py-2">Status</th>
                    <th className="px-3 py-2">Triggered by</th>
                  </tr>
                </thead>
                <tbody>
                  {data.recent_deployments.map((row) => (
                    <tr key={row.id} className="border-t border-line">
                      <td className="px-3 py-2">{row.application?.name ?? '—'}</td>
                      <td className="px-3 py-2 font-mono">{row.version ?? '—'}</td>
                      <td className="px-3 py-2">
                        <StatusBadge status={row.status} />
                      </td>
                      <td className="px-3 py-2">{row.triggered_by ?? row.trigger_source ?? '—'}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </section>
      </div>
    </div>
  );
}
