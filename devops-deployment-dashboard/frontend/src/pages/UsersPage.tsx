import { FormEvent, useMemo, useState } from 'react';
import { ConfirmDialog, EmptyState, ErrorState, PageHeader } from '../components/ui';
import { useFetch } from '../hooks/useFetch';
import { createUser, deleteUser, updateUser } from '../services/api';
import type { User } from '../types';
import { extractItems } from '../utils/lists';

export function UsersPage() {
  const { data, error, loading, reload } = useFetch<unknown>('/api/users');
  const rows = useMemo(() => extractItems<User>(data), [data]);
  const [open, setOpen] = useState(false);
  const [pending, setPending] = useState<User | null>(null);
  const [formError, setFormError] = useState<string | null>(null);

  async function onCreate(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = new FormData(event.currentTarget);
    setFormError(null);
    try {
      await createUser({
        name: form.get('name'),
        email: form.get('email'),
        password: form.get('password'),
        role: form.get('role'),
      });
      setOpen(false);
      await reload();
    } catch (err) {
      setFormError(err instanceof Error ? err.message : 'Could not create user');
    }
  }

  if (loading) {
    return <div className="text-slate-400">Loading users…</div>;
  }
  if (error) {
    return <ErrorState message={error} onRetry={reload} />;
  }

  return (
    <div>
      <PageHeader
        title="Users"
        subtitle="Role changes are enforced by Laravel policies, not only by this UI."
        actions={
          <button type="button" className="rounded-md bg-sky-500 px-3 py-2 text-sm text-ink" onClick={() => setOpen(true)}>
            Add user
          </button>
        }
      />
      {formError ? <div className="mb-4 text-sm text-rose-200">{formError}</div> : null}
      {rows.length === 0 ? (
        <EmptyState title="No users" body="Create an operator account." />
      ) : (
        <div className="overflow-x-auto rounded-lg border border-line">
          <table className="w-full text-left text-sm">
            <thead className="bg-white/5 text-slate-400">
              <tr>
                <th className="px-3 py-2">Name</th>
                <th className="px-3 py-2">Email</th>
                <th className="px-3 py-2">Role</th>
                <th className="px-3 py-2" />
              </tr>
            </thead>
            <tbody>
              {rows.map((row) => (
                <tr key={row.id} className="border-t border-line">
                  <td className="px-3 py-2">{row.name}</td>
                  <td className="px-3 py-2">{row.email}</td>
                  <td className="px-3 py-2">
                    <select
                      defaultValue={row.role}
                      className="rounded-md border border-line bg-ink px-2 py-1"
                      onChange={async (event) => {
                        await updateUser(row.id, { role: event.target.value });
                        await reload();
                      }}
                    >
                      <option value="admin">admin</option>
                      <option value="developer">developer</option>
                      <option value="viewer">viewer</option>
                    </select>
                  </td>
                  <td className="px-3 py-2 text-right">
                    <button type="button" className="text-rose-300" onClick={() => setPending(row)}>
                      Delete
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {open ? (
        <div className="fixed inset-0 z-40 grid place-items-center bg-black/60 p-4">
          <form onSubmit={onCreate} className="w-full max-w-md space-y-3 rounded-lg border border-line bg-panel p-5">
            <h2 className="text-lg font-semibold">New user</h2>
            <label className="block text-sm">Name<input required name="name" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
            <label className="block text-sm">Email<input required type="email" name="email" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
            <label className="block text-sm">Password<input required minLength={12} type="password" name="password" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2" /></label>
            <label className="block text-sm">Role
              <select name="role" className="mt-1 w-full rounded-md border border-line bg-ink px-3 py-2">
                <option value="viewer">viewer</option>
                <option value="developer">developer</option>
                <option value="admin">admin</option>
              </select>
            </label>
            <div className="flex justify-end gap-2">
              <button type="button" onClick={() => setOpen(false)}>Cancel</button>
              <button type="submit" className="rounded-md bg-sky-500 px-3 py-2 text-sm text-ink">Create</button>
            </div>
          </form>
        </div>
      ) : null}

      <ConfirmDialog
        open={Boolean(pending)}
        title="Delete user?"
        body={pending ? `Remove ${pending.email}. You cannot delete your own admin account through the API.` : ''}
        confirmLabel="Delete"
        onCancel={() => setPending(null)}
        onConfirm={async () => {
          if (!pending) {
            return;
          }
          await deleteUser(pending.id);
          setPending(null);
          await reload();
        }}
      />
    </div>
  );
}
