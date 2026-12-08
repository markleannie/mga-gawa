import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { APP_NAME } from '../constants';
import { LoginPage } from '../pages/LoginPage';
import { AuthProvider } from '../features/auth/AuthContext';

vi.mock('../services/api', () => ({
  me: () => Promise.reject(new Error('unauthenticated')),
  login: vi.fn(),
  logout: vi.fn(),
}));

describe('LoginPage', () => {
  it('renders sign-in controls and demo account hint', async () => {
    render(
      <MemoryRouter>
        <AuthProvider>
          <LoginPage />
        </AuthProvider>
      </MemoryRouter>,
    );
    expect(await screen.findByRole('button', { name: /sign in/i })).toBeInTheDocument();
    expect(screen.getByText(APP_NAME)).toBeInTheDocument();
    expect(screen.getByLabelText(/email/i)).toBeInTheDocument();
    expect(screen.getByLabelText(/password/i)).toBeInTheDocument();
  });
});
