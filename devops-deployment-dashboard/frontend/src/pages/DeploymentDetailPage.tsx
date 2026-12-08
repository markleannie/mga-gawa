import { useEffect, useState } from 'react';
import { useParams } from 'react-router-dom';
import { ConfirmDialog, EmptyState, ErrorState, PageHeader, StatusBadge } from '../components/ui';
import { useAuth } from '../features/auth/AuthContext';
import { canDeploy } from '../features/auth/permissions';
import { useFetch } from '../hooks/useFetch';
import { rollbackDeployment } from '../services/api';
import type { Deployment, DeploymentLog } from '../types';

export function DeploymentDetailPage() {
  const { id } = useParams();
  const { user } = useAuth();
  const deployment = useFetch<Deployment>(id ? `/api/deployments/${id}` : null);
  const logs = useFetch<DeploymentLog[]>(id ? `/api/deployments/${id}/logs` : null);
  const [q, setQ] = useState('');
  const [confirm, setConfirm] = useState(false);

  useEffect(() => {
    const status = deployment.data?.status;
    if (!status || !['queued', 'running', 'pending'].includes(status)) {
      return;
    }
    const timer = window.setInterval(() => {
      void deployment.reload();
      void logs.reload();
    }, 3000);
    return () => window.clearInterval(timer);
  }, [deployment.data?.status, deployment.reload, logs.reload]);

  if (deployment.loading) {
    return <div className="text-slate-400">Loading deployment…</div>;
  }
  if (deployment.error) {
    return <ErrorState message={deployment.error} onRetry={deployment.reload} />;
  }
  if (!deployment.data) {
    return <EmptyState title="Not found" body="This deployment is not visible." />;
  }

  const filtered = (logs.data ?? []).filter((line) => line.message.toLowerCase().includes(q.toLowerCase()));

  return (
    <div>
      <PageHeader
        title={`${deployment.data.application?.name ?? 'Deployment'} ${deployment.data.version ?? ''}`}
        subtitle={`${deployment.data.branch} · ${deployment.data.commit_sha?.slice(0, 12) ?? 'no sha'}`}
        actions={
          canDeploy(user?.role) ? (
            <button type="button" className="rounded-md border border-line px-3 py-2 text-sm" onClick={() => setConfirm(true)}>
              Rollback previous success
            </button>
          ) : null
        }
      />
      <StatusBadge status={deployment.data.status} />
      {deployment.data.error_message ? <p className="mt-3 text-sm text-rose-300">{deployment.data.error_message}</p> : null}

      <label className="mt-6 block text-sm">
        Search logs
        <input value={q} onChange={(e) => setQ(e.target.value)} className="mt-1 w-full max-w-md rounded-md border border-line bg-ink px-3 py-2" />
      </label>
      <pre className="mt-4 overflow-auto rounded-lg border border-line bg-black/40 p-4 text-xs leading-6 text-slate-200">
        {filtered.length === 0
          ? 'No log lines yet.'
          : filtered.map((line) => `[${new Date(line.logged_at).toLocaleTimeString()}] ${line.level.toUpperCase()} ${line.message}`).join('\n')}
      </pre>

      <ConfirmDialog
        open={confirm}
        title="Roll back?"
        body="This restores the previous successful image on the registered host, then runs a health check."
        confirmLabel="Rollback"
        onCancel={() => setConfirm(false)}
        onConfirm={async () => {
          await rollbackDeployment(deployment.data!.id);
          setConfirm(false);
          await deployment.reload();
        }}
      />
    </div>
  );
}
