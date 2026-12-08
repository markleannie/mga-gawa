import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import App from '../App';
import type { User } from '../types';

const viewer: User = { id: 3, name: 'Viewer', email: 'viewer@demo.local', role: 'viewer' };

vi.mock('../features/auth/AuthContext', async () => {
  const actual = await vi.importActual<typeof import('../features/auth/AuthContext')>('../features/auth/AuthContext');
  return {
    ...actual,
    useAuth: () => ({
      user: viewer,
      loading: false,
      login: vi.fn(),
      logout: vi.fn(),
    }),
  };
});

vi.mock('../hooks/useFetch', () => ({
  useFetch: () => ({ data: null, error: null, loading: false, reload: vi.fn() }),
}));

vi.mock('../services/api', () => ({
  me: () => Promise.resolve({ success: true, message: 'OK', data: viewer }),
  login: vi.fn(),
  logout: vi.fn(),
}));

describe('admin-only routes', () => {
  it.each(['/users', '/audit-logs', '/settings'])('blocks viewers from %s', (path) => {
    render(
      <MemoryRouter initialEntries={[path]}>
        <App />
      </MemoryRouter>,
    );
    expect(screen.getByText('Not available for your role')).toBeInTheDocument();
  });

  it('still renders the dashboard', () => {
    render(
      <MemoryRouter initialEntries={['/']}>
        <App />
      </MemoryRouter>,
    );
    expect(screen.queryByText('Not available for your role')).not.toBeInTheDocument();
  });
});
