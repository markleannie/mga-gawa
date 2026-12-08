import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { DashboardPage } from '../pages/DashboardPage';

const overview = {
  applications: 0,
  running_containers: 0,
  deployments_today: 0,
  failed_deployments: 0,
  healthy_applications: 0,
  unhealthy_applications: 0,
};

const base = { overview, server: null, applications: [], recent_deployments: [] };

// Mutable so each test can swap the payload the mocked hook returns.
let payload: unknown = base;

vi.mock('../features/auth/AuthContext', () => ({
  useAuth: () => ({ user: null, loading: false, login: vi.fn(), logout: vi.fn() }),
}));

vi.mock('../hooks/useFetch', () => ({
  useFetch: () => ({ data: payload, error: null, loading: false, reload: vi.fn() }),
}));

function renderDashboard(data: unknown) {
  payload = data;
  render(
    <MemoryRouter>
      <DashboardPage />
    </MemoryRouter>,
  );
}

describe('dashboard queue warnings', () => {
  it('surfaces a stalled deployment', () => {
    renderDashboard({
      ...base,
      warnings: [
        {
          code: 'queue_stalled',
          count: 2,
          oldest_seconds: 742,
          message: '2 deployments have been queued for up to 742s with no worker picking them up.',
        },
      ],
    });

    expect(screen.getByRole('heading', { name: 'Overview' })).toBeInTheDocument();
    expect(screen.getByRole('status')).toHaveTextContent('no worker picking them up');
  });

  it('renders no banner when there is nothing to warn about', () => {
    renderDashboard({ ...base, warnings: [] });
    expect(screen.queryByRole('status')).not.toBeInTheDocument();
  });

  it('tolerates a response with no warnings field', () => {
    renderDashboard(base);
    expect(screen.getByRole('heading', { name: 'Overview' })).toBeInTheDocument();
    expect(screen.queryByRole('status')).not.toBeInTheDocument();
  });
});
