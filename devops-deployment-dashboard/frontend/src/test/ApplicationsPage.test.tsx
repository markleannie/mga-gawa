import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { ApplicationsPage } from '../pages/ApplicationsPage';
import { AuthProvider } from '../features/auth/AuthContext';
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
  useFetch: () => ({
    data: {
      data: [
        {
          id: 1,
          name: 'Portfolio API',
          environment: 'production',
          current_version: 'v1',
          status: 'unknown',
          is_demo: true,
          latest_health: { status: 'unknown' },
          repository_url: 'https://github.com/example/portfolio-api',
        },
      ],
    },
    error: null,
    loading: false,
    reload: vi.fn(),
  }),
}));

describe('ApplicationsPage permissions', () => {
  it('does not show deploy for viewers', () => {
    render(
      <MemoryRouter>
        <AuthProvider>
          <ApplicationsPage />
        </AuthProvider>
      </MemoryRouter>,
    );
    expect(screen.getByText('Portfolio API')).toBeInTheDocument();
    expect(screen.queryByRole('button', { name: /deploy/i })).not.toBeInTheDocument();
    expect(screen.queryByRole('button', { name: /register application/i })).not.toBeInTheDocument();
  });
});
