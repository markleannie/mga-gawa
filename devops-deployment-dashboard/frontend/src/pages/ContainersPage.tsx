import { useMemo, useState } from 'react';
import { ConfirmDialog, EmptyState, ErrorState, PageHeader, StatusBadge } from '../components/ui';
import { useAuth } from '../features/auth/AuthContext';
import { canDeploy } from '../features/auth/permissions';
import { useFetch } from '../hooks/useFetch';
import { containerAction, containerLogs } from '../services/api';
import type { Container } from '../types';
import { formatBytes, formatRelative } from '../utils/format';
import { extractItems } from '../utils/lists';

export function ContainersPage() {
  const { user } = useAuth();
  const { data, error, loading, reload } = useFetch<unknown>('/api/containers');
  const rows = useMemo(() => extractItems<Container>(data), [data]);
  const [pending, setPending] = useState<{ id: number; name: string; action: 'start' | 'stop' | 'restart' } | null>(null);
  const [logText, setLogText] = useState<string | null>(null);

  if (loading) {
    return <div className="text-slate-400">Reading Docker state…</div>;
  }
  if (error) {
    return <ErrorState message={error} onRetry={reload} />;
  }

  return (
    <div>
      <PageHeader title="Containers" subtitle="Names come from application mappings. Live CPU/memory is requested from the host driver." />
      {rows.length === 0 ? (
        <EmptyState title="No observed containers" body="Snapshots appear after a host sync. If Docker is unreachable, values stay empty rather than invented." />
      ) : (
        <div className="overflow-x-auto rounded-lg border border-line">
          <table className="w-full text-left text-sm">
            <thead className="bg-white/5 text-slate-400">
              <tr>
                <th className="px-3 py-2">Container</th>
                <th className="px-3 py-2">Image</th>
                <th className="px-3 py-2">Status</th>
                <th className="px-3 py-2">CPU</th>
                <th className="px-3 py-2">Memory</th>
                <th className="px-3 py-2">Health</th>
                <th className="px-3 py-2">Observed</th>
                <th className="px-3 py-2" />
              </tr>
            </thead>
            <tbody>
              {rows.map((row) => (
                <tr key={row.id} className="border-t border-line">
                  <td className="px-3 py-2 font-mono">{row.name}</td>
                  <td className="px-3 py-2 font-mono text-xs">{row.image ?? '—'}</td>
                  <td className="px-3 py-2">
                    <StatusBadge status={row.status} />
                  </td>
                  <td className="px-3 py-2">{row.cpu_percent == null ? 'Unavailable' : `${row.cpu_percent}%`}</td>
                  <td className="px-3 py-2">{formatBytes(row.memory_usage_bytes)}</td>
                  <td className="px-3 py-2">
                    <StatusBadge status={row.health} />
                  </td>
                  <td className="px-3 py-2">{formatRelative(row.observed_at)}</td>
                  <td className="px-3 py-2 text-right space-x-2">
                    <button
                      type="button"
                      className="text-sky-300"
                      onClick={async () => {
                        const res = await containerLogs(row.id);
                        setLogText((res.data as { logs?: string }).logs ?? '');
                      }}
                    >
                      Logs
                    </button>
                    {canDeploy(user?.role) ? (
                      <>
                        <button type="button" className="text-sky-300" onClick={() => setPending({ id: row.id, name: row.name, action: 'restart' })}>
                          Restart
                        </button>
                        <button type="button" className="text-sky-300" onClick={() => setPending({ id: row.id, name: row.name, action: 'start' })}>
                          Start
                        </button>
                        <button type="button" className="text-rose-300" onClick={() => setPending({ id: row.id, name: row.name, action: 'stop' })}>
                          Stop
                        </button>
                      </>
                    ) : null}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
      {logText !== null ? (
        <pre className="mt-4 max-h-80 overflow-auto rounded-lg border border-line bg-black/40 p-4 text-xs">{logText || 'No logs returned.'}</pre>
      ) : null}
      <ConfirmDialog
        open={Boolean(pending)}
        title={`${pending?.action} container?`}
        body={pending ? `This will ${pending.action} ${pending.name}. Only mapped application containers are allowed.` : ''}
        confirmLabel={pending?.action ?? 'Confirm'}
        onCancel={() => setPending(null)}
        onConfirm={async () => {
          if (!pending) {
            return;
          }
          await containerAction(pending.id, pending.action);
          setPending(null);
          await reload();
        }}
      />
    </div>
  );
}
