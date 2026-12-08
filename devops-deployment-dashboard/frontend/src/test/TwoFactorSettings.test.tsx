import { fireEvent, render, screen } from '@testing-library/react';
import { beforeEach, expect, it, vi } from 'vitest';
import { TwoFactorSettings } from '../components/TwoFactorSettings';

const mock = vi.hoisted(() => ({ api: vi.fn() }));
vi.mock('../services/api', () => ({ api: mock.api }));
beforeEach(() => { mock.api.mockReset(); });

it('confirms enrollment before showing recovery codes and clears the password', async () => {
  const onChange = vi.fn().mockResolvedValue(undefined);
  mock.api.mockResolvedValueOnce({ data: { secret: 'SETUPKEY' } })
    .mockResolvedValueOnce({ data: { recovery_codes: ['one-use-code'] } });
  render(<TwoFactorSettings enabled={false} required onChange={onChange} />);
  fireEvent.change(screen.getByLabelText('Account password'), { target: { value: 'AccountPass!2026' } });
  fireEvent.click(screen.getByRole('button', { name: 'Set up authenticator' }));
  expect(await screen.findByText('SETUPKEY')).toBeVisible();
  expect(screen.queryByText('one-use-code')).not.toBeInTheDocument();
  fireEvent.change(screen.getByLabelText('Authenticator or recovery code'), { target: { value: '123456' } });
  fireEvent.click(screen.getByRole('button', { name: 'Confirm authenticator' }));
  expect(await screen.findByText('one-use-code')).toBeVisible();
  expect(screen.getByLabelText('Account password')).toHaveValue('');
  expect(onChange).toHaveBeenCalled();
  expect(mock.api).toHaveBeenLastCalledWith('/api/profile/two-factor/confirm', expect.objectContaining({ method: 'POST', body: JSON.stringify({ password: 'AccountPass!2026', code: '123456' }) }));
});

it('keeps MFA enabled if disabling is rejected', async () => {
  mock.api.mockRejectedValue(new Error('Invalid authenticator code.'));
  render(<TwoFactorSettings enabled required={false} />);
  fireEvent.change(screen.getByLabelText('Account password'), { target: { value: 'AccountPass!2026' } });
  fireEvent.change(screen.getByLabelText('Authenticator or recovery code'), { target: { value: 'wrong' } });
  fireEvent.click(screen.getByRole('button', { name: 'Disable two-factor authentication' }));
  expect(await screen.findByRole('alert')).toHaveTextContent('Invalid authenticator code.');
  expect(screen.getByText('Enabled.')).toBeVisible();
});
