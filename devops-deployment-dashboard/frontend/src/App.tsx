import { Navigate, Route, Routes } from 'react-router-dom';
import { useAuth } from './features/auth/AuthContext';
import { canManageInfra, canManageUsers, canReadAudit } from './features/auth/permissions';
import type { Role } from './types';
import { AppLayout } from './layouts/AppLayout';
import { LoginPage } from './pages/LoginPage';
import { DashboardPage } from './pages/DashboardPage';
import { ApplicationsPage } from './pages/ApplicationsPage';
import { ApplicationDetailPage } from './pages/ApplicationDetailPage';
import { DeploymentsPage } from './pages/DeploymentsPage';
import { DeploymentDetailPage } from './pages/DeploymentDetailPage';
import { ContainersPage } from './pages/ContainersPage';
import { ServersPage } from './pages/ServersPage';
import { MonitoringPage } from './pages/MonitoringPage';
import { LogsPage } from './pages/LogsPage';
import { AuditLogsPage } from './pages/AuditLogsPage';
import { UsersPage } from './pages/UsersPage';
import { ProfilePage } from './pages/ProfilePage';
import { SettingsPage } from './pages/SettingsPage';
import { NotFoundPage } from './pages/NotFoundPage';

function Guard({ children }: { children: React.ReactNode }) {
  const { user, loading } = useAuth();
  if (loading) {
    return <div className="p-8 text-slate-400">Loading session…</div>;
  }
  if (!user) {
    return <Navigate to="/login" replace />;
  }
  return <>{children}</>;
}

function RoleGate({
  allowed,
  children,
}: {
  allowed: (role: Role | undefined) => boolean;
  children: React.ReactNode;
}) {
  const { user } = useAuth();
  if (!user || !allowed(user.role)) {
    return (
      <div className="rounded-lg border border-line bg-panel p-6">
        <h1 className="text-lg font-semibold">Not available for your role</h1>
        <p className="mt-2 text-sm text-slate-400">Ask an administrator if you need access to this page.</p>
      </div>
    );
  }
  return <>{children}</>;
}

export default function App() {
  return (
    <Routes>
      <Route path="/login" element={<LoginPage />} />
      <Route
        path="/"
        element={
          <Guard>
            <AppLayout />
          </Guard>
        }
      >
        <Route index element={<DashboardPage />} />
        <Route path="applications" element={<ApplicationsPage />} />
        <Route path="applications/:id" element={<ApplicationDetailPage />} />
        <Route path="deployments" element={<DeploymentsPage />} />
        <Route path="deployments/:id" element={<DeploymentDetailPage />} />
        <Route path="containers" element={<ContainersPage />} />
        <Route path="servers" element={<ServersPage />} />
        <Route path="monitoring" element={<MonitoringPage />} />
        <Route path="logs" element={<LogsPage />} />
        <Route
          path="audit-logs"
          element={
            <RoleGate allowed={canReadAudit}>
              <AuditLogsPage />
            </RoleGate>
          }
        />
        <Route
          path="users"
          element={
            <RoleGate allowed={canManageUsers}>
              <UsersPage />
            </RoleGate>
          }
        />
        <Route
          path="settings"
          element={
            <RoleGate allowed={canManageInfra}>
              <SettingsPage />
            </RoleGate>
          }
        />
        <Route path="profile" element={<ProfilePage />} />
      </Route>
      {/* Without this an unmatched address renders a blank page, because there
          is no layout to fall back to. */}
      <Route path="*" element={<NotFoundPage />} />
    </Routes>
  );
}
