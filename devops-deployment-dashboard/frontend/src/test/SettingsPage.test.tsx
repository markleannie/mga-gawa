import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { SettingsPage } from '../pages/SettingsPage';
import { AuthProvider } from '../features/auth/AuthContext';
import type { User } from '../types';

const admin: User = { id: 1, name: 'Admin', email: 'admin@demo.local', role: 'admin' };

vi.mock('../features/auth/AuthContext', async () => {
  const actual = await vi.importActual<typeof import('../features/auth/AuthContext')>('../features/auth/AuthContext');
  return {
    ...actual,
    useAuth: () => ({
      user: admin,
      loading: false,
      login: vi.fn(),
      logout: vi.fn(),
    }),
  };
});

vi.mock('../hooks/useFetch', () => ({
  // useFetch unwraps the API envelope, so the page sees the payload directly.
  useFetch: () => ({
    data: {
      app_name: 'DevOps Deployment Dashboard',
      deploy_root: '/opt/apps',
      server_driver: 'ssh',
      frontend_url: 'http://localhost:8080',
      notification_channels: ['database', 'slack'],
    },
    error: null,
    loading: false,
    reload: vi.fn(),
  }),
}));

vi.mock('../services/api', () => ({
  // The provider is only here to satisfy the router tree; useAuth is mocked.
  me: () => new Promise(() => {}),
  notifications: () => Promise.resolve({ data: { items: [], unread_count: 0 } }),
  markNotificationRead: vi.fn(),
}));

describe('SettingsPage', () => {
  it('shows which channels platform events are delivered to', () => {
    render(
      <MemoryRouter>
        <AuthProvider>
          <SettingsPage />
        </AuthProvider>
      </MemoryRouter>,
    );

    expect(screen.getByText('Event channels')).toBeInTheDocument();
    expect(screen.getByText('database, slack')).toBeInTheDocument();
  });
});