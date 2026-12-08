import { fireEvent, render, screen, waitFor } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { LogsPage } from '../pages/LogsPage';
import { AuthProvider } from '../features/auth/AuthContext';

vi.mock('../features/auth/AuthContext', async () => {
  const actual = await vi.importActual<typeof import('../features/auth/AuthContext')>('../features/auth/AuthContext');
  return {
    ...actual,
    useAuth: () => ({
      user: { id: 1, name: 'A', email: 'a@b.c', role: 'admin' },
      loading: false,
      login: vi.fn(),
      logout: vi.fn(),
    }),
  };
});

const fetchMock = vi.fn();

vi.stubGlobal('fetch', fetchMock);

function envelope(data: unknown) {
  return Promise.resolve({
    ok: true,
    status: 200,
    json: () => Promise.resolve({ success: true, message: 'OK', data }),
  });
}

const deployment = {
  id: 7,
  application: { name: 'Portfolio API' },
  status: 'success',
  created_at: '2024-01-01T00:00:00Z',
};

function requestedPaths(): string[] {
  return fetchMock.mock.calls.map(([url]) => String(url));
}

beforeEach(() => {
  fetchMock.mockReset();
  fetchMock.mockImplementation((url: string) => {
    if (url === '/api/deployments' || url.startsWith('/api/deployments?')) {
      return envelope([deployment]);
    }
    return envelope([]);
  });
});

function renderPage() {
  return render(
    <MemoryRouter>
      <AuthProvider>
        <LogsPage />
      </AuthProvider>
    </MemoryRouter>,
  );
}

describe('LogsPage filtering', () => {
  it('loads logs for the selected deployment', async () => {
    renderPage();

    fireEvent.click(await screen.findByText('Portfolio API'));

    await waitFor(() => {
      expect(requestedPaths()).toContain('/api/deployments/7/logs');
    });
    expect(await screen.findByText('No log lines match this filter.')).toBeInTheDocument();
  });

  it('re-queries the backend when the filter text changes', async () => {
    renderPage();

    fireEvent.click(await screen.findByText('Portfolio API'));
    await waitFor(() => {
      expect(requestedPaths()).toContain('/api/deployments/7/logs');
    });

    fetchMock.mockClear();
    fireEvent.change(screen.getByPlaceholderText('Filter log text'), { target: { value: 'boom' } });

    await waitFor(
      () => {
        expect(requestedPaths()).toContain('/api/deployments/7/logs?q=boom');
      },
      { timeout: 2000 },
    );
  });
});
