import type { ApiEnvelope } from '../types';

function readCookie(name: string): string | null {
  const match = document.cookie.split('; ').find((row) => row.startsWith(`${name}=`));
  return match ? decodeURIComponent(match.split('=').slice(1).join('=')) : null;
}

async function csrf(): Promise<void> {
  await fetch('/sanctum/csrf-cookie', { credentials: 'include' });
}

export async function api<T>(path: string, init: RequestInit = {}): Promise<ApiEnvelope<T>> {
  const headers = new Headers(init.headers);
  headers.set('Accept', 'application/json');
  headers.set('X-Requested-With', 'XMLHttpRequest');
  if (init.body && !(init.body instanceof FormData)) {
    headers.set('Content-Type', 'application/json');
  }
  const xsrf = readCookie('XSRF-TOKEN');
  if (xsrf) {
    headers.set('X-XSRF-TOKEN', xsrf);
  }

  const response = await fetch(path, { ...init, headers, credentials: 'include' });
  const json = (await response.json().catch(() => null)) as ApiEnvelope<T> | null;
  if (!response.ok) {
    const validation = (json as { errors?: Record<string, string[]> } | null)?.errors;
    const message = validation ? Object.values(validation).flat()[0] : json?.message;
    const error = new Error(message ?? 'Request failed') as Error & { status: number; payload: unknown };
    error.status = response.status;
    error.payload = json;
    throw error;
  }
  return json as ApiEnvelope<T>;
}

export async function login(email: string, password: string, code?: string) {
  await csrf();
  return api('/api/auth/login', { method: 'POST', body: JSON.stringify({ email, password, code }) });
}

export const logout = () => api('/api/auth/logout', { method: 'POST' });
export const me = () => api('/api/auth/me');
export const dashboard = () => api('/api/dashboard');
export const applications = (query = '') => api(`/api/applications${query}`);
export const application = (id: number | string) => api(`/api/applications/${id}`);
export const createApplication = (body: unknown) =>
  api('/api/applications', { method: 'POST', body: JSON.stringify(body) });
export const updateApplication = (id: number, body: unknown) =>
  api(`/api/applications/${id}`, { method: 'PUT', body: JSON.stringify(body) });
export const deleteApplication = (id: number) => api(`/api/applications/${id}`, { method: 'DELETE' });
export const deployApplication = (id: number) => api(`/api/applications/${id}/deploy`, { method: 'POST' });
export const githubStatus = (id: number) => api(`/api/applications/${id}/github`);
export const runHealthCheck = (id: number) => api(`/api/applications/${id}/health-check`, { method: 'POST' });
export const deployments = (query = '') => api(`/api/deployments${query}`);
export const deployment = (id: number | string) => api(`/api/deployments/${id}`);
export const deploymentLogs = (id: number | string, query = '') => api(`/api/deployments/${id}/logs${query}`);
export const rollbackDeployment = (id: number) => api(`/api/deployments/${id}/rollback`, { method: 'POST' });
export const servers = () => api('/api/servers');
export const createServer = (body: unknown) => api('/api/servers', { method: 'POST', body: JSON.stringify(body) });
export const updateServer = (id: number, body: unknown) =>
  api(`/api/servers/${id}`, { method: 'PUT', body: JSON.stringify(body) });
export const deleteServer = (id: number) => api(`/api/servers/${id}`, { method: 'DELETE' });
export const serverMetrics = (id: number) => api(`/api/servers/${id}/metrics`);
export const refreshMetrics = () => api('/api/servers/refresh-metrics', { method: 'POST' });
export const containers = () => api('/api/containers');
export const containerAction = (id: number, action: 'start' | 'stop' | 'restart') =>
  api(`/api/containers/${id}/${action}`, { method: 'POST' });
export const containerLogs = (id: number) => api(`/api/containers/${id}/logs`);
export const healthIndex = () => api('/api/health');
export const metricsIndex = () => api('/api/metrics');
export const auditLogs = (query = '') => api(`/api/audit-logs${query}`);
export const users = () => api('/api/users');
export const createUser = (body: unknown) => api('/api/users', { method: 'POST', body: JSON.stringify(body) });
export const updateUser = (id: number, body: unknown) =>
  api(`/api/users/${id}`, { method: 'PUT', body: JSON.stringify(body) });
export const deleteUser = (id: number) => api(`/api/users/${id}`, { method: 'DELETE' });
export const profile = () => api('/api/profile');
export const changePassword = (currentPassword: string, password: string, passwordConfirmation: string) =>
  api('/api/profile/password', {
    method: 'PUT',
    body: JSON.stringify({ current_password: currentPassword, password, password_confirmation: passwordConfirmation }),
  });
export const settings = () => api('/api/settings');
export const notifications = () => api('/api/notifications');
export const markNotificationRead = (id: number | string) =>
  api(`/api/notifications/${id}/read`, { method: 'POST' });
