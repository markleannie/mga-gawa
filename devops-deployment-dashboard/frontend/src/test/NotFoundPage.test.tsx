import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import App from '../App';
import { APP_NAME } from '../constants';
import { NotFoundPage } from '../pages/NotFoundPage';
import type { User } from '../types';

const admin: User = { id: 1, name: 'Admin', email: 'admin@demo.local', role: 'admin' };

let currentUser: User | null = admin;

vi.mock('../features/auth/AuthContext', async () => {
  const actual = await vi.importActual<typeof import('../features/auth/AuthContext')>(
    '../features/auth/AuthContext',
  );
  return {
    ...actual,
    useAuth: () => ({ user: currentUser, loading: false, login: vi.fn(), logout: vi.fn() }),
  };
});

vi.mock('../hooks/useFetch', () => ({
  useFetch: () => ({ data: null, error: null, loading: false, reload: vi.fn() }),
}));

vi.mock('../services/api', () => ({
  me: () => Promise.resolve({ success: true, message: 'OK', data: admin }),
  login: vi.fn(),
  logout: vi.fn(),
}));

describe('unknown routes', () => {
  it('renders a 404 instead of a blank page for a signed-in user', () => {
    render(
      <MemoryRouter initialEntries={['/does-not-exist']}>
        <App />
      </MemoryRouter>,
    );
    expect(screen.getByRole('heading', { name: '404' })).toBeInTheDocument();
    expect(screen.getByText(APP_NAME)).toBeInTheDocument();
    expect(screen.getByRole('link', { name: /back to the dashboard/i })).toBeInTheDocument();
  });

  it('sends an unauthenticated visitor to the login form', () => {
    currentUser = null;

    render(
      <MemoryRouter initialEntries={['/does-not-exist']}>
        <NotFoundPage />
      </MemoryRouter>,
    );

    expect(screen.queryByRole('heading', { name: '404' })).not.toBeInTheDocument();

    currentUser = admin;
  });
});
