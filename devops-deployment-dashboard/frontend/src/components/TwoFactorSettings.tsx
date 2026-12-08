import { useState } from 'react';
import { api } from '../services/api';

export function TwoFactorSettings({ enabled, required, onChange }: { enabled: boolean; required: boolean; onChange?: () => Promise<void> }) {
  const [active, setActive] = useState(enabled);
  const [password, setPassword] = useState('');
  const [code, setCode] = useState('');
  const [secret, setSecret] = useState<string | null>(null);
  const [recovery, setRecovery] = useState<string[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  async function update(action: 'enable' | 'confirm' | 'disable' | 'recovery-codes') {
    setBusy(true);
    setError(null);
    try {
      const suffix = action === 'confirm' || action === 'recovery-codes' ? `/${action}` : '';
      const response = await api<{ secret?: string; recovery_codes?: string[] }>(`/api/profile/two-factor${suffix}`, {
        method: action === 'disable' ? 'DELETE' : 'POST', body: JSON.stringify({ password, code }),
      });
      if (action === 'enable') setSecret(response.data.secret ?? null);
      else {
        if (action !== 'recovery-codes') setActive(action === 'confirm');
        setSecret(null);
        setRecovery(response.data?.recovery_codes ?? []);
        setPassword('');
        setCode('');
        await onChange?.();
      }
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not update two-factor authentication');
    } finally {
      setBusy(false);
    }
  }

  return <section className="space-y-3 rounded-lg border border-line bg-panel p-5">
    <h2 className="text-lg font-semibold">Two-factor authentication</h2>
    <p className="text-sm text-slate-400">{active ? 'Enabled.' : 'Add an authenticator to protect your account.'}{required ? ' Required for privileged access.' : ''}</p>
    {error ? <p role="alert" className="text-sm text-rose-200">{error}</p> : null}
    {secret ? <div className="text-sm"><p>Enter this setup key manually in your authenticator, then confirm its six-digit code.</p><code className="break-all select-all">{secret}</code></div> : null}
    {recovery.length ? <div className="text-sm"><p>Save these recovery codes somewhere private. Each can be used once.</p><pre className="select-all">{recovery.join('\n')}</pre><button onClick={() => setRecovery([])} type="button">I saved my recovery codes</button></div> : null}
    <label className="block text-sm">Account password<input type="password" autoComplete="current-password" value={password} onChange={(event) => setPassword(event.target.value)} className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
    {active || secret ? <label className="block text-sm">Authenticator or recovery code<input autoComplete="one-time-code" value={code} onChange={(event) => setCode(event.target.value)} className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label> : null}
    <div className="flex flex-wrap gap-2">
      <button disabled={busy || !password || Boolean(secret && !code)} type="button" onClick={() => void update(active ? 'disable' : secret ? 'confirm' : 'enable')} className="rounded-md bg-sky-500 px-3 py-2 text-sm text-ink disabled:opacity-50">{active ? 'Disable two-factor authentication' : secret ? 'Confirm authenticator' : 'Set up authenticator'}</button>
      {active ? <button disabled={busy || !password || !code} type="button" onClick={() => void update('recovery-codes')} className="rounded-md border border-line px-3 py-2 text-sm">Replace recovery codes</button> : null}
    </div>
  </section>;
}
