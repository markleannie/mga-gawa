import { FormEvent, useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import { ConfirmDialog, DemoTag, EmptyState, ErrorState, PageHeader, StatusBadge } from '../components/ui';
import { useAuth } from '../features/auth/AuthContext';
import { canDeploy, canManageInfra } from '../features/auth/permissions';
import { useFetch } from '../hooks/useFetch';
import { createApplication, deleteApplication, deployApplication } from '../services/api';
import type { Application, Server } from '../types';
import { extractItems } from '../utils/lists';
import { formatRelative } from '../utils/format';

export function ApplicationsPage() {
  const { user } = useAuth();
  const { data, error, loading, reload } = useFetch<unknown>('/api/applications');
  const servers = useFetch<unknown>('/api/servers');
  const apps = useMemo(() => extractItems<Application>(data), [data]);
  const serverList = useMemo(() => extractItems<Server>(servers.data), [servers.data]);
  const [open, setOpen] = useState(false);
  const [pendingDelete, setPendingDelete] = useState<Application | null>(null);
  const [formError, setFormError] = useState<string | null>(null);
  const [deploying, setDeploying] = useState<number | null>(null);

  async function onCreate(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = new FormData(event.currentTarget);
    setFormError(null);
    try {
      await createApplication({
        name: form.get('name'),
        description: form.get('description') || null,
        branch: form.get('branch') || 'main',
        environment: form.get('environment'),
        docker_container: form.get('docker_container'),
        docker_compose_file: form.get('docker_compose_file') || 'docker-compose.yml',
        deployment_path: form.get('deployment_path'),
        health_check_url: form.get('health_check_url') || null,
        repository_url: form.get('repository_url') || null,
        repository_owner: form.get('repository_owner') || null,
        repository_name: form.get('repository_name') || null,
        server_id: Number(form.get('server_id')),
        github_token: form.get('github_token') || null,
        webhook_secret: form.get('webhook_secret') || null,
      });
      setOpen(false);
      await reload();
    } catch (err) {
      setFormError(err instanceof Error ? err.message : 'Could not create application');
    }
  }

  async function onDeploy(app: Application) {
    setDeploying(app.id);
    try {
      await deployApplication(app.id);
      await reload();
    } catch (err) {
      setFormError(err instanceof Error ? err.message : 'Deploy failed');
    } finally {
      setDeploying(null);
    }
  }

  if (loading) {
    return <div className="text-slate-400">Loading applications…</div>;
  }
  if (error) {
    return <ErrorState message={error} onRetry={reload} />;
  }

  return (
    <div>
      <PageHeader
        title="Applications"
        subtitle="Registered workloads, mapped containers, and health from live checks."
        actions={
          canManageInfra(user?.role) ? (
            <button type="button" className="rounded-md bg-sky-500 px-3 py-2 text-sm text-ink" onClick={() => setOpen(true)}>
              Register application
            </button>
          ) : null
        }
      />
      {formError ? <div className="mb-4 rounded-md bg-rose-500/15 p-3 text-sm text-rose-200">{formError}</div> : null}
      {apps.length === 0 ? (
        <EmptyState title="No applications" body="An admin can register an application and bind it to a server, image, and health endpoint." />
      ) : (
        <div className="overflow-x-auto rounded-lg border border-line">
          <table className="w-full text-left text-sm">
            <thead className="bg-white/5 text-slate-400">
              <tr>
                <th className="px-3 py-2">Application</th>
                <th className="px-3 py-2">Environment</th>
                <th className="px-3 py-2">Version</th>
                <th className="px-3 py-2">Status</th>
                <th className="px-3 py-2">Health</th>
                <th className="px-3 py-2">Last deployment</th>
                <th className="px-3 py-2">Repository</th>
                <th className="px-3 py-2" />
              </tr>
            </thead>
            <tbody>
              {apps.map((app) => (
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
                    <StatusBadge status={app.status} />
                  </td>
                  <td className="px-3 py-2">
                    <StatusBadge status={app.latest_health?.status ?? 'unknown'} />
                  </td>
                  <td className="px-3 py-2">{formatRelative(app.latest_deployment?.created_at)}</td>
                  <td className="px-3 py-2 font-mono text-xs">{app.repository_url ?? '—'}</td>
                  <td className="px-3 py-2 text-right space-x-2">
                    {canDeploy(user?.role) ? (
                      <button
                        type="button"
                        className="text-sky-300"
                        disabled={deploying === app.id}
                        onClick={() => onDeploy(app)}
                      >
                        {deploying === app.id ? 'Queuing…' : 'Deploy'}
                      </button>
                    ) : null}
                    {canManageInfra(user?.role) ? (
                      <button type="button" className="text-rose-300" onClick={() => setPendingDelete(app)}>
                        Delete
                      </button>
                    ) : null}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {open ? (
        <div className="fixed inset-0 z-40 grid place-items-center bg-black/60 p-4">
          <form onSubmit={onCreate} className="max-h-[90vh] w-full max-w-2xl overflow-y-auto rounded-lg border border-line bg-panel p-5">
            <h2 className="text-lg font-semibold">Register application</h2>
            <p className="mt-1 text-sm text-slate-400">Paths must stay under DEPLOY_ROOT. Tokens are stored encrypted and never returned by the API.</p>
            <div className="mt-4 grid gap-3 sm:grid-cols-2">
              <label className="text-sm">Name<input required name="name" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
              <label className="text-sm">Environment
                <select name="environment" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2">
                  <option value="development">development</option>
                  <option value="staging">staging</option>
                  <option value="production">production</option>
                </select>
              </label>
              <label className="text-sm">Container<input required name="docker_container" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
              <label className="text-sm">Branch<input name="branch" defaultValue="main" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
              <label className="text-sm sm:col-span-2">Deployment path<input required name="deployment_path" placeholder="/opt/apps/my-app" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
              <label className="text-sm">Compose file<input name="docker_compose_file" defaultValue="docker-compose.yml" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
              <label className="text-sm">Server
                <select required name="server_id" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2">
                  {serverList.map((server) => (
                    <option key={server.id} value={server.id}>{server.name}</option>
                  ))}
                </select>
              </label>
              <label className="text-sm sm:col-span-2">Health check URL<input name="health_check_url" type="url" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
              <label className="text-sm sm:col-span-2">Repository URL<input name="repository_url" type="url" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
              <label className="text-sm">Repo owner<input name="repository_owner" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
              <label className="text-sm">Repo name<input name="repository_name" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
              <label className="text-sm">GitHub PAT<input name="github_token" type="password" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
              <label className="text-sm">Webhook secret<input name="webhook_secret" type="password" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
              <label className="text-sm sm:col-span-2">Description<textarea name="description" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
            </div>
            <div className="mt-5 flex justify-end gap-2">
              <button type="button" className="px-3 py-2 text-sm" onClick={() => setOpen(false)}>Cancel</button>
              <button type="submit" className="rounded-md bg-sky-500 px-3 py-2 text-sm text-ink">Save</button>
            </div>
          </form>
        </div>
      ) : null}

      <ConfirmDialog
        open={Boolean(pendingDelete)}
        title="Delete application?"
        body={pendingDelete ? `This removes ${pendingDelete.name} from the dashboard. It does not delete remote files.` : ''}
        confirmLabel="Delete"
        onCancel={() => setPendingDelete(null)}
        onConfirm={async () => {
          if (!pendingDelete) {
            return;
          }
          await deleteApplication(pendingDelete.id);
          setPendingDelete(null);
          await reload();
        }}
      />
    </div>
  );
}
