import { useEffect, useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import { EmptyState, ErrorState, PageHeader, StatusBadge } from '../components/ui';
import { useFetch } from '../hooks/useFetch';
import type { Deployment, DeploymentLog } from '../types';
import { extractItems } from '../utils/lists';

export function LogsPage() {
  const { data, error, loading, reload } = useFetch<unknown>('/api/deployments');
  const rows = useMemo(() => extractItems<Deployment>(data), [data]);
  const [selected, setSelected] = useState<number | null>(null);
  const [q, setQ] = useState('');
  const [debouncedQ, setDebouncedQ] = useState('');

  useEffect(() => {
    const timer = window.setTimeout(() => setDebouncedQ(q), 300);

    return () => window.clearTimeout(timer);
  }, [q]);

  const logs = useFetch<unknown>(
    selected === null ? null : `/api/deployments/${selected}/logs${debouncedQ ? `?q=${encodeURIComponent(debouncedQ)}` : ''}`,
  );
  const lines = useMemo(() => extractItems<DeploymentLog>(logs.data), [logs.data]);

  if (loading) {
    return <div className="text-slate-400">Loading log sources…</div>;
  }
  if (error) {
    return <ErrorState message={error} onRetry={reload} />;
  }

  return (
    <div>
      <PageHeader title="Logs" subtitle="Deployment-scoped logs stored by the runner. Filtering is server-side once a deployment is selected." />
      {rows.length === 0 ? (
        <EmptyState title="No deployments to inspect" body="Logs appear after a queued job writes structured events." />
      ) : (
        <div className="grid gap-4 lg:grid-cols-[280px_1fr]">
          <ul className="rounded-lg border border-line divide-y divide-line">
            {rows.map((row) => (
              <li key={row.id}>
                <button
                  type="button"
                  className={`block w-full px-3 py-3 text-left text-sm ${selected === row.id ? 'bg-sky-500/10' : ''}`}
                  onClick={() => setSelected(row.id)}
                >
                  <div>{row.application?.name}</div>
                  <StatusBadge status={row.status} />
                </button>
              </li>
            ))}
          </ul>
          <div>
            <input
              value={q}
              onChange={(e) => setQ(e.target.value)}
              placeholder="Filter log text"
              className="mb-3 w-full rounded-md border border-line bg-ink px-3 py-2 text-sm"
            />
            <pre className="min-h-64 overflow-auto rounded-lg border border-line bg-black/40 p-4 text-xs leading-6">
              {logs.error
                ? logs.error
                : selected === null
                  ? 'Select a deployment to load logs.'
                  : logs.loading
                    ? 'Loading logs…'
                    : lines.length === 0
                      ? 'No log lines match this filter.'
                      : lines.map((line) => `[${line.logged_at}] ${line.level} ${line.message}`).join('\n')}
            </pre>
            {selected ? (
              <Link className="mt-3 inline-block text-sm text-sky-300" to={`/deployments/${selected}`}>
                Open deployment
              </Link>
            ) : null}
          </div>
        </div>
      )}
    </div>
  );
}
