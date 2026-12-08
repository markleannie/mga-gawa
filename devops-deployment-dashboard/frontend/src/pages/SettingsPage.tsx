import { ErrorState, PageHeader } from '../components/ui';
import { useAuth } from '../features/auth/AuthContext';
import { canManageInfra } from '../features/auth/permissions';
import { useFetch } from '../hooks/useFetch';
import { markNotificationRead, notifications } from '../services/api';
import { useEffect, useState } from 'react';

interface Settings {
  app_name: string;
  deploy_root: string;
  server_driver: string;
  frontend_url: string;
  notification_channels: string[];
}

interface Note {
  id: string;
  data: { title?: string; body?: string; event?: string };
  read_at: string | null;
}

interface NotificationsPayload {
  items: Note[];
  unread_count: number;
}

export function SettingsPage() {
  const { user } = useAuth();
  const settings = useFetch<Settings>(canManageInfra(user?.role) ? '/api/settings' : null);
  const [notes, setNotes] = useState<Note[]>([]);
  const unread = notes.filter((note) => note.read_at === null).length;

  useEffect(() => {
    notifications()
      .then((res) => setNotes((res.data as NotificationsPayload | undefined)?.items ?? []))
      .catch(() => setNotes([]));
  }, []);

  async function markRead(note: Note) {
    setNotes((current) =>
      current.map((item) => (item.id === note.id ? { ...item, read_at: new Date().toISOString() } : item)),
    );
    try {
      await markNotificationRead(note.id);
    } catch {
      setNotes((current) =>
        current.map((item) => (item.id === note.id ? { ...item, read_at: null } : item)),
      );
    }
  }

  return (
    <div>
      <PageHeader title="Settings" subtitle="System values from configuration. Secrets are never displayed." />
      {!canManageInfra(user?.role) ? (
        <p className="text-sm text-slate-400">System settings are limited to administrators. Notifications for this account are still listed below.</p>
      ) : settings.loading ? (
        <p className="text-sm text-slate-400">Loading settings…</p>
      ) : settings.error ? (
        <ErrorState message={settings.error} onRetry={settings.reload} />
      ) : (
        <dl className="grid gap-3 sm:grid-cols-2">
          <div className="rounded-lg border border-line bg-panel p-4">
            <dt className="text-xs uppercase text-slate-400">App</dt>
            <dd>{settings.data?.app_name ?? '—'}</dd>
          </div>
          <div className="rounded-lg border border-line bg-panel p-4">
            <dt className="text-xs uppercase text-slate-400">Deploy root</dt>
            <dd className="font-mono text-sm">{settings.data?.deploy_root ?? '—'}</dd>
          </div>
          <div className="rounded-lg border border-line bg-panel p-4">
            <dt className="text-xs uppercase text-slate-400">Default driver</dt>
            <dd>{settings.data?.server_driver ?? '—'}</dd>
          </div>
          <div className="rounded-lg border border-line bg-panel p-4">
            <dt className="text-xs uppercase text-slate-400">Frontend URL</dt>
            <dd>{settings.data?.frontend_url ?? '—'}</dd>
          </div>
          <div className="rounded-lg border border-line bg-panel p-4">
            <dt className="text-xs uppercase text-slate-400">Event channels</dt>
            <dd className="font-mono text-sm">
              {(settings.data?.notification_channels ?? []).join(', ') || '—'}
            </dd>
          </div>
        </dl>
      )}

      <h2 className="mt-8 mb-3 text-sm uppercase tracking-wide text-slate-400">
        Notifications{unread > 0 ? <span className="ml-2 text-sky-300">{unread} unread</span> : null}
      </h2>
      <ul className="space-y-2">
        {notes.length === 0 ? <li className="text-sm text-slate-400">No notifications yet.</li> : null}
        {notes.map((note) => (
          <li
            key={note.id}
            className={`rounded-lg border border-line bg-panel p-3 text-sm ${
              note.read_at === null ? 'border-sky-500/40' : 'opacity-70'
            }`}
          >
            <div className="flex items-start justify-between gap-3">
              <div>
                <div className="font-medium">{note.data.title ?? note.data.event}</div>
                <div className="text-slate-400">{note.data.body}</div>
              </div>
              {note.read_at === null ? (
                <button
                  type="button"
                  className="shrink-0 text-xs text-sky-300 hover:text-sky-200"
                  onClick={() => void markRead(note)}
                >
                  Mark read
                </button>
              ) : null}
            </div>
          </li>
        ))}
      </ul>
    </div>
  );
}
