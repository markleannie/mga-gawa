import { fireEvent, render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { ProfilePage } from '../pages/ProfilePage';
import type { User } from '../types';

const user: User = { id: 1, name: 'Dev', email: 'dev@demo.local', role: 'developer' };

type State = { error?: Error };

let state: State = {};

vi.mock('../features/auth/AuthContext', async () => {
  const actual = await vi.importActual<typeof import('../features/auth/AuthContext')>(
    '../features/auth/AuthContext',
  );
  return {
    ...actual,
    useAuth: () => ({ user, loading: false, login: vi.fn(), logout: vi.fn() }),
  };
});

const changePassword = vi.fn((_current: string, _next: string, _confirm: string) =>
  state.error
    ? Promise.reject(state.error)
    : Promise.resolve({ success: true, message: 'OK', data: user }),
);

vi.mock('../services/api', () => ({
  changePassword: (current: string, next: string, confirm: string) => changePassword(current, next, confirm),
}));

function fill(selection: string | RegExp, value: string) {
  fireEvent.change(screen.getByLabelText(selection), { target: { value } });
}

describe('ProfilePage', () => {
  beforeEach(() => {
    state = {};
  });

  it('shows the account summary without exposing anything sensitive', () => {
    render(
      <MemoryRouter>
        <ProfilePage />
      </MemoryRouter>,
    );
    expect(screen.getByText('dev@demo.local')).toBeInTheDocument();
    expect(screen.getByText('Dev')).toBeInTheDocument();
    expect(screen.getByRole('heading', { name: 'Change password' })).toBeInTheDocument();
  });

  it('submits the three password fields', async () => {
    render(
      <MemoryRouter>
        <ProfilePage />
      </MemoryRouter>,
    );

    fill(/current password/i, 'OldPassw0rd!');
    fill(/^new password$/i, 'N3w!Passw0rd#2026');
    fill(/confirm new password/i, 'N3w!Passw0rd#2026');
    fireEvent.click(screen.getByRole('button', { name: /update password/i }));

    expect(changePassword).toHaveBeenCalledWith('OldPassw0rd!', 'N3w!Passw0rd#2026', 'N3w!Passw0rd#2026');
    expect(await screen.findByText(/password updated/i)).toBeInTheDocument();
  });

  it('surfaces the validation error instead of failing silently', async () => {
    state.error = new Error('That is not your current password.');
    render(
      <MemoryRouter>
        <ProfilePage />
      </MemoryRouter>,
    );

    fill(/current password/i, 'WrongPassw0rd!');
    fill(/^new password$/i, 'N3w!Passw0rd#2026');
    fill(/confirm new password/i, 'N3w!Passw0rd#2026');
    fireEvent.click(screen.getByRole('button', { name: /update password/i }));

    expect(await screen.findByText('That is not your current password.')).toBeInTheDocument();
    expect(screen.queryByText(/password updated/i)).not.toBeInTheDocument();
  });
});