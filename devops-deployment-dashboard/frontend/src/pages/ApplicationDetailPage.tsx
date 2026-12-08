import { FormEvent, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { ConfirmDialog, DemoTag, EmptyState, ErrorState, PageHeader, StatusBadge } from '../components/ui';
import { useAuth } from '../features/auth/AuthContext';
import { canDeploy, canManageInfra } from '../features/auth/permissions';
import { useFetch } from '../hooks/useFetch';
import { deployApplication, runHealthCheck, updateApplication } from '../services/api';
import type { Application } from '../types';
import { formatRelative } from '../utils/format';

interface GithubPayload {
  available: boolean;
  reason?: string;
  repository?: { full_name?: string; default_branch?: string };
  commit?: { sha?: string; message?: string; author?: string };
  workflow?: { status?: string; conclusion?: string; html_url?: string };
}

export function ApplicationDetailPage() {
  const { id } = useParams();
  const { user } = useAuth();
  const { data, error, loading, reload } = useFetch<Application>(id ? `/api/applications/${id}` : null);
  const github = useFetch<GithubPayload>(id ? `/api/applications/${id}/github` : null);
  const [confirmDeploy, setConfirmDeploy] = useState(false);
  const [message, setMessage] = useState<string | null>(null);

  async function onSave(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!data) {
      return;
    }
    const form = new FormData(event.currentTarget);
    try {
      await updateApplication(data.id, {
        description: form.get('description'),
        branch: form.get('branch'),
        health_check_url: form.get('health_check_url') || null,
        github_token: form.get('github_token') || null,
        webhook_secret: form.get('webhook_secret') || null,
      });
      setMessage('Configuration saved.');
      await reload();
    } catch (err) {
      setMessage(err instanceof Error ? err.message : 'Save failed');
    }
  }

  if (loading) {
    return <div className="text-slate-400">Loading application…</div>;
  }
  if (error) {
    return <ErrorState message={error} onRetry={reload} />;
  }
  if (!data) {
    return <EmptyState title="Not found" body="That application is not visible to this account." />;
  }

  return (
    <div>
      <PageHeader
        title={data.name}
        subtitle={`${data.environment} · ${data.docker_container ?? 'no container mapping'}`}
        actions={
          <div className="flex gap-2">
            {canDeploy(user?.role) ? (
              <button type="button" className="rounded-md bg-sky-500 px-3 py-2 text-sm text-ink" onClick={() => setConfirmDeploy(true)}>
                Deploy
              </button>
            ) : null}
            <button
              type="button"
              className="rounded-md border border-line px-3 py-2 text-sm"
              onClick={async () => {
                await runHealthCheck(data.id);
                await reload();
              }}
            >
              Run health check
            </button>
          </div>
        }
      />
      <DemoTag show={data.is_demo} />
      {message ? <div className="mb-4 text-sm text-slate-300">{message}</div> : null}

      <div className="grid gap-4 lg:grid-cols-3">
        <div className="rounded-lg border border-line bg-panel p-4">
          <div className="text-xs uppercase text-slate-400">Version</div>
          <div className="mt-1 font-mono">{data.current_version ?? '—'}</div>
        </div>
        <div className="rounded-lg border border-line bg-panel p-4">
          <div className="text-xs uppercase text-slate-400">Health</div>
          <div className="mt-1">
            <StatusBadge status={data.latest_health?.status} />
            <div className="mt-2 text-sm text-slate-400">
              HTTP {data.latest_health?.http_status ?? '—'} · {data.latest_health?.latency_ms ?? '—'} ms ·{' '}
              {formatRelative(data.latest_health?.checked_at)}
            </div>
          </div>
        </div>
        <div className="rounded-lg border border-line bg-panel p-4">
          <div className="text-xs uppercase text-slate-400">Server</div>
          <div className="mt-1">{data.server?.name ?? '—'}</div>
        </div>
      </div>

      <section className="mt-6 rounded-lg border border-line bg-panel p-4">
        <h2 className="text-sm uppercase tracking-wide text-slate-400">GitHub</h2>
        {!github.data?.available ? (
          <p className="mt-2 text-sm text-slate-400">{github.data?.reason ?? 'Unavailable — no PAT or GitHub API error.'}</p>
        ) : (
          <dl className="mt-3 grid gap-2 text-sm sm:grid-cols-2">
            <div>Repository: {github.data.repository?.full_name ?? '—'}</div>
            <div>Commit: {github.data.commit?.sha?.slice(0, 12) ?? '—'}</div>
            <div className="sm:col-span-2">{github.data.commit?.message ?? '—'}</div>
            <div>Actions: {github.data.workflow?.conclusion ?? github.data.workflow?.status ?? 'Unavailable'}</div>
          </dl>
        )}
      </section>

      {canManageInfra(user?.role) ? (
        <form onSubmit={onSave} className="mt-6 rounded-lg border border-line bg-panel p-4 space-y-3">
          <h2 className="text-sm uppercase tracking-wide text-slate-400">Configuration</h2>
          <label className="block text-sm">Branch<input name="branch" defaultValue={data.branch} className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
          <label className="block text-sm">Health check URL<input name="health_check_url" defaultValue={data.health_check_url ?? ''} className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
          <label className="block text-sm">Description<textarea name="description" defaultValue={data.description ?? ''} className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
          <label className="block text-sm">Rotate GitHub PAT<input name="github_token" type="password" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
          <label className="block text-sm">Rotate webhook secret<input name="webhook_secret" type="password" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
          <p className="text-xs text-slate-500">Existing secrets are never shown. Leave blank to keep current values. Token present: {data.github?.has_token ? 'yes' : 'no'}.</p>
          <button type="submit" className="rounded-md bg-sky-500 px-3 py-2 text-sm text-ink">Save</button>
        </form>
      ) : (
        <p className="mt-6 text-sm text-slate-400">Viewers and developers cannot change application configuration.</p>
      )}

      <Link className="mt-6 inline-block text-sm text-sky-300" to="/deployments">
        Open deployments
      </Link>

      <ConfirmDialog
        open={confirmDeploy}
        title="Trigger deployment?"
        body={`This queues a real deploy for ${data.name} on its registered host.`}
        confirmLabel="Deploy"
        onCancel={() => setConfirmDeploy(false)}
        onConfirm={async () => {
          await deployApplication(data.id);
          setConfirmDeploy(false);
          await reload();
          await github.reload();
        }}
      />
    </div>
  );
}
