import { Link, Navigate } from 'react-router-dom';
import { APP_NAME } from '../constants';
import { useAuth } from '../features/auth/AuthContext';

export function NotFoundPage() {
  const { user, loading } = useAuth();

  // An unauthenticated visitor has nothing useful to see here, and the sidebar
  // links it renders would all bounce back to the login form anyway.
  if (!loading && !user) {
    return <Navigate to="/login" replace />;
  }

  return (
    <div className="min-h-screen grid place-items-center p-6">
      <div className="w-full max-w-md rounded-xl border border-line bg-panel p-8 text-center">
        <div className="text-xs uppercase tracking-[0.25em] text-sky-400">{APP_NAME}</div>
        <h1 className="mt-2 text-3xl font-semibold">404</h1>
        <p className="mt-2 text-sm text-slate-400">
          That address does not match any page in the dashboard.
        </p>
        <Link
          to="/"
          className="mt-6 inline-block rounded-md bg-sky-500 px-4 py-2 text-sm font-medium text-ink"
        >
          Back to the dashboard
        </Link>
      </div>
    </div>
  );
}
