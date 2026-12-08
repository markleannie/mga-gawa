import { FormEvent, useState } from 'react';
import { Navigate } from 'react-router-dom';
import { APP_NAME } from '../constants';
import { useAuth } from '../features/auth/AuthContext';

export function LoginPage() {
  const { user, loading, login } = useAuth();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [code, setCode] = useState('');
  const [error, setError] = useState<string | null>(null);
  const [submitting, setSubmitting] = useState(false);

  if (!loading && user) {
    return <Navigate to="/" replace />;
  }

  async function onSubmit(event: FormEvent) {
    event.preventDefault();
    setSubmitting(true);
    setError(null);
    try {
      if (code) await login(email, password, code);
      else await login(email, password);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Login failed');
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <div className="min-h-screen grid place-items-center p-6">
      <form onSubmit={onSubmit} className="w-full max-w-md rounded-xl border border-line bg-panel p-8">
        <div className="text-xs uppercase tracking-[0.25em] text-sky-400">{APP_NAME}</div>
        <h1 className="mt-2 text-2xl font-semibold">Sign in</h1>
        <p className="mt-1 text-sm text-slate-400">Session cookies, hashed passwords, role-aware access.</p>
        {error ? <div className="mt-4 rounded-md bg-rose-500/15 p-3 text-sm text-rose-200">{error}</div> : null}
        <label className="mt-6 block text-sm">
          Email
          <input
            className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            type="email"
            autoComplete="username"
            required
          />
        </label>
        <label className="mt-4 block text-sm">
          Password
          <input
            className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            type="password"
            autoComplete="current-password"
            required
          />
        </label>
        <label className="mt-4 block text-sm">
          Authenticator or recovery code (if enabled)
          <input className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2"
            value={code} onChange={(event) => setCode(event.target.value)} autoComplete="one-time-code" />
        </label>
        <button
          type="submit"
          disabled={submitting}
          className="mt-6 w-full rounded-md bg-sky-500 py-2 text-sm font-medium text-ink disabled:opacity-50"
        >
          {submitting ? 'Signing in…' : 'Sign in'}
        </button>
        <p className="mt-4 text-xs text-slate-500">
          Accounts are provisioned by an administrator. If this environment was seeded with demo data, the seeded
          credentials are listed in the seeder and must be rotated before any shared deployment.
        </p>
      </form>
    </div>
  );
}
