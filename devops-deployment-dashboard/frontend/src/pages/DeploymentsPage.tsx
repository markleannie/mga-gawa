import { useMemo } from 'react';
import { Link } from 'react-router-dom';
import { EmptyState, ErrorState, PageHeader, StatusBadge } from '../components/ui';
import { useFetch } from '../hooks/useFetch';
import type { Deployment } from '../types';
import { formatDuration, formatRelative } from '../utils/format';
import { extractItems } from '../utils/lists';

export function DeploymentsPage() {
  const { data, error, loading, reload } = useFetch<unknown>('/api/deployments');
  const rows = useMemo(() => extractItems<Deployment>(data), [data]);

  if (loading) {
    return <div className="text-slate-400">Loading deployments…</div>;
  }
  if (error) {
    return <ErrorState message={error} onRetry={reload} />;
  }

  return (
    <div>
      <PageHeader title="Deployments" subtitle="Queued, running, and completed jobs. Success is only recorded after a health check." />
      {rows.length === 0 ? (
        <EmptyState title="No deployments" body="Trigger a deploy from an application or wait for a verified GitHub webhook." />
      ) : (
        <div className="overflow-x-auto rounded-lg border border-line">
          <table className="w-full text-left text-sm">
            <thead className="bg-white/5 text-slate-400">
              <tr>
                <th className="px-3 py-2">Application</th>
                <th className="px-3 py-2">Version</th>
                <th className="px-3 py-2">Branch</th>
                <th className="px-3 py-2">Status</th>
                <th className="px-3 py-2">Duration</th>
                <th className="px-3 py-2">Triggered by</th>
                <th className="px-3 py-2">When</th>
              </tr>
            </thead>
            <tbody>
              {rows.map((row) => (
                <tr key={row.id} className="border-t border-line">
                  <td className="px-3 py-2">
                    <Link className="text-sky-300" to={`/deployments/${row.id}`}>
                      {row.application?.name ?? '—'}
                    </Link>
                  </td>
                  <td className="px-3 py-2 font-mono">{row.version ?? '—'}</td>
                  <td className="px-3 py-2">{row.branch}</td>
                  <td className="px-3 py-2">
                    <StatusBadge status={row.status} />
                  </td>
                  <td className="px-3 py-2">{formatDuration(row.duration)}</td>
                  <td className="px-3 py-2">{row.triggered_by ?? row.trigger_source ?? '—'}</td>
                  <td className="px-3 py-2">{formatRelative(row.created_at)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}
