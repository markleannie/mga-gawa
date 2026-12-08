import { FormEvent, useMemo, useState } from 'react';
import { ConfirmDialog, DemoTag, EmptyState, ErrorState, MetricCard, PageHeader, metricOrUnavailable } from '../components/ui';
import { useAuth } from '../features/auth/AuthContext';
import { canManageInfra } from '../features/auth/permissions';
import { useFetch } from '../hooks/useFetch';
import { createServer, deleteServer, refreshMetrics, serverMetrics } from '../services/api';
import type { Server } from '../types';
import { extractItems } from '../utils/lists';

export function ServersPage() {
  const { user } = useAuth();
  const { data, error, loading, reload } = useFetch<unknown>('/api/servers');
  const rows = useMemo(() => extractItems<Server>(data), [data]);
  const [open, setOpen] = useState(false);
  const [pending, setPending] = useState<Server | null>(null);
  const [formError, setFormError] = useState<string | null>(null);

  async function onCreate(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = new FormData(event.currentTarget);
    setFormError(null);
    try {
      await createServer({
        name: form.get('name'),
        host: form.get('host'),
        ssh_port: Number(form.get('ssh_port') || 22),
        ssh_user: form.get('ssh_user'),
        driver: form.get('driver'),
        ssh_private_key: form.get('ssh_private_key') || null,
        host_fingerprint: form.get('host_fingerprint') || null,
      });
      setOpen(false);
      await reload();
    } catch (err) {
      setFormError(err instanceof Error ? err.message : 'Could not register server');
    }
  }

  if (loading) {
    return <div className="text-slate-400">Loading servers…</div>;
  }
  if (error) {
    return <ErrorState message={error} onRetry={reload} />;
  }

  return (
    <div>
      <PageHeader
        title="Servers"
        subtitle="Remote Linux hosts. Metrics are collected over the allowlisted SSH/local driver — never fabricated."
        actions={
          <div className="flex gap-2">
            <button type="button" className="rounded-md border border-line px-3 py-2 text-sm" onClick={() => refreshMetrics()}>
              Refresh metrics
            </button>
            {canManageInfra(user?.role) ? (
              <button type="button" className="rounded-md bg-sky-500 px-3 py-2 text-sm text-ink" onClick={() => setOpen(true)}>
                Add server
              </button>
            ) : null}
          </div>
        }
      />
      {formError ? <div className="mb-4 text-sm text-rose-200">{formError}</div> : null}
      {rows.length === 0 ? (
        <EmptyState title="No servers" body="Register a host with an SSH user, encrypted private key, and host key fingerprint." />
      ) : (
        <div className="space-y-4">
          {rows.map((server) => (
            <section key={server.id} className="rounded-lg border border-line bg-panel p-4">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <div>
                  <h2 className="text-lg font-medium">
                    {server.name} <DemoTag show={server.is_demo} />
                  </h2>
                  <p className="text-sm text-slate-400">
                    {server.ssh_user}@{server.host} · driver {server.driver} · {server.status}
                  </p>
                </div>
                <div className="flex gap-2">
                  <button
                    type="button"
                    className="text-sm text-sky-300"
                    onClick={async () => {
                      await serverMetrics(server.id);
                      await reload();
                    }}
                  >
                    Live metrics
                  </button>
                  {canManageInfra(user?.role) ? (
                    <button type="button" className="text-sm text-rose-300" onClick={() => setPending(server)}>
                      Remove
                    </button>
                  ) : null}
                </div>
              </div>
              <div className="mt-4 grid gap-3 sm:grid-cols-3">
                <MetricCard label="CPU" value={server.metrics.available ? metricOrUnavailable(server.metrics.cpu_percent, '%') : 'Unavailable'} />
                <MetricCard label="Memory" value={server.metrics.available ? metricOrUnavailable(server.metrics.memory_percent, '%') : 'Unavailable'} />
                <MetricCard label="Disk" value={server.metrics.available ? metricOrUnavailable(server.metrics.disk_percent, '%') : 'Unavailable'} />
              </div>
            </section>
          ))}
        </div>
      )}

      {open ? (
        <div className="fixed inset-0 z-40 grid place-items-center bg-black/60 p-4">
          <form onSubmit={onCreate} className="w-full max-w-xl rounded-lg border border-line bg-panel p-5 space-y-3">
            <h2 className="text-lg font-semibold">Register Linux host</h2>
            <label className="block text-sm">Name<input required name="name" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
            <label className="block text-sm">Host<input required name="host" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
            <label className="block text-sm">SSH port<input name="ssh_port" defaultValue="22" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
            <label className="block text-sm">SSH user<input required name="ssh_user" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
            <label className="block text-sm">Driver
              <select name="driver" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2">
                <option value="ssh">ssh</option>
                <option value="local">local</option>
              </select>
            </label>
            <label className="block text-sm">Host fingerprint SHA-256<input name="host_fingerprint" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
            <label className="block text-sm">Private key<textarea name="ssh_private_key" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2 font-mono text-xs" rows={6} /></label>
            <div className="flex justify-end gap-2">
              <button type="button" onClick={() => setOpen(false)}>Cancel</button>
              <button type="submit" className="rounded-md bg-sky-500 px-3 py-2 text-sm text-ink">Save</button>
            </div>
          </form>
        </div>
      ) : null}

      <ConfirmDialog
        open={Boolean(pending)}
        title="Remove server?"
        body={pending ? `Remove ${pending.name} from inventory. Applications bound to it must be reassigned.` : ''}
        confirmLabel="Remove"
        onCancel={() => setPending(null)}
        onConfirm={async () => {
          if (!pending) {
            return;
          }
          await deleteServer(pending.id);
          setPending(null);
          await reload();
        }}
      />
    </div>
  );
}
