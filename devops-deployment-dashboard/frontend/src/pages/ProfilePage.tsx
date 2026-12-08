import { FormEvent, useState } from 'react';
import { TwoFactorSettings } from '../components/TwoFactorSettings';
import { PageHeader } from '../components/ui';
import { useAuth } from '../features/auth/AuthContext';
import { changePassword } from '../services/api';

export function ProfilePage() {
  const { user, refresh } = useAuth();
  const [current, setCurrent] = useState('');
  const [next, setNext] = useState('');
  const [confirm, setConfirm] = useState('');
  const [formError, setFormError] = useState<string | null>(null);
  const [saved, setSaved] = useState(false);

  async function onSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setFormError(null);
    setSaved(false);
    try {
      await changePassword(current, next, confirm);
      setCurrent('');
      setNext('');
      setConfirm('');
      setSaved(true);
    } catch (err) {
      setFormError(err instanceof Error ? err.message : 'Could not change password');
      setSaved(false);
    }
  }

  const rules = ['at least 12 characters', 'upper and lower case', 'a number', 'a symbol'];

  return (
    <div>
      <PageHeader title="Profile" subtitle="Your account. The password policy applies to self-service changes too." />
      <div className="max-w-md space-y-4">
        <dl className="rounded-lg border border-line bg-panel p-4 text-sm">
          <div className="grid grid-cols-[5rem_1fr] gap-2">
            <dt className="text-slate-400">Name</dt>
            <dd>{user?.name}</dd>
            <dt className="text-slate-400">Email</dt>
            <dd>{user?.email}</dd>
            <dt className="text-slate-400">Role</dt>
            <dd className="uppercase tracking-wide">{user?.role}</dd>
          </div>
        </dl>

        <TwoFactorSettings enabled={Boolean(user?.two_factor_enabled)} required={Boolean(user?.two_factor_required)} onChange={refresh} />

        <form onSubmit={onSubmit} className="space-y-3 rounded-lg border border-line bg-panel p-5">
          <h2 className="text-lg font-semibold">Change password</h2>
          {formError ? <div className="text-sm text-rose-200">{formError}</div> : null}
          {saved ? <div className="text-sm text-emerald-300">Password updated. Other sessions were signed out.</div> : null}
          <label className="block text-sm">
            Current password
            <input
              required
              type="password"
              autoComplete="current-password"
              value={current}
              onChange={(event) => setCurrent(event.target.value)}
              className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2"
            />
          </label>
          <label className="block text-sm">
            New password
            <input
              required
              minLength={12}
              type="password"
              autoComplete="new-password"
              value={next}
              onChange={(event) => setNext(event.target.value)}
              className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2"
            />
          </label>
          <label className="block text-sm">
            Confirm new password
            <input
              required
              minLength={12}
              type="password"
              autoComplete="new-password"
              value={confirm}
              onChange={(event) => setConfirm(event.target.value)}
              className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2"
            />
          </label>
          <p className="text-xs text-slate-400">Must contain: {rules.join(', ')}.</p>
          <button type="submit" className="rounded-md bg-sky-500 px-3 py-2 text-sm text-ink">
            Update password
          </button>
        </form>
      </div>
    </div>
  );
}