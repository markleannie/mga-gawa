import { NavLink, Outlet } from 'react-router-dom';
import { APP_NAME } from '../constants';
import { useAuth } from '../features/auth/AuthContext';
import { canManageUsers, canReadAudit } from '../features/auth/permissions';

const links = [
  ['/', 'Dashboard', 'all'],
  ['/applications', 'Applications', 'all'],
  ['/deployments', 'Deployments', 'all'],
  ['/containers', 'Containers', 'all'],
  ['/servers', 'Servers', 'all'],
  ['/monitoring', 'Monitoring', 'all'],
  ['/logs', 'Logs', 'all'],
  ['/audit-logs', 'Audit Logs', 'audit'],
  ['/users', 'Users', 'users'],
  ['/settings', 'Settings', 'all'],
] as const;

export function AppLayout() {
  const { user, logout } = useAuth();

  return (
    <div className="min-h-screen grid grid-cols-1 md:grid-cols-[240px_1fr]">
      <aside className="border-b md:border-b-0 md:border-r border-line bg-panel/80 p-4">
        <div className="mb-6">
          <div className="text-xs uppercase tracking-[0.2em] text-sky-400">{APP_NAME}</div>
        </div>
        <nav className="flex md:flex-col gap-1 overflow-x-auto">
          {links
            .filter(([, , scope]) => {
              if (scope === 'users') {
                return canManageUsers(user?.role);
              }
              if (scope === 'audit') {
                return canReadAudit(user?.role);
              }
              return true;
            })
            .map(([to, label]) => (
            <NavLink
              key={to}
              to={to}
              end={to === '/'}
              className={({ isActive }) =>
                `px-3 py-2 rounded-md text-sm whitespace-nowrap ${isActive ? 'bg-sky-500/15 text-sky-200' : 'text-slate-300 hover:bg-white/5'}`
              }
            >
              {label}
            </NavLink>
          ))}
        </nav>
        <div className="mt-8 text-xs text-slate-400">
          <div>{user?.name}</div>
          <div className="uppercase tracking-wide">{user?.role}</div>
          <div className="mt-3 flex gap-3">
            <NavLink end to="/profile" className="text-sky-300">
              Profile
            </NavLink>
            <button type="button" className="text-sky-300" onClick={() => logout()}>
              Sign out
            </button>
          </div>
        </div>
      </aside>
      <main className="p-4 md:p-8">
        {user?.two_factor_required && !user.two_factor_enabled ? <p className="mb-4 text-sm text-amber-200">Enable two-factor authentication in <NavLink to="/profile" className="underline">Profile</NavLink> to access this dashboard.</p> : null}
        <Outlet />
      </main>
    </div>
  );
}
