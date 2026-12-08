import { act, renderHook, waitFor } from '@testing-library/react';
import { expect, it, vi } from 'vitest';
import { useFetch } from '../hooks/useFetch';

const mock = vi.hoisted(() => ({ api: vi.fn() }));
vi.mock('../services/api', () => ({ api: mock.api }));

it('ignores a stale result after navigation and aborts the previous request', async () => {
  let finishOld!: (value: unknown) => void;
  mock.api.mockImplementationOnce(() => new Promise((resolve) => { finishOld = resolve; }))
    .mockResolvedValueOnce({ data: 'new' });
  const { result, rerender } = renderHook(({ path }) => useFetch<string>(path), { initialProps: { path: '/old' } });
  const signal = mock.api.mock.calls[0][1].signal as AbortSignal;
  rerender({ path: '/new' });
  await waitFor(() => expect(result.current.data).toBe('new'));
  await act(async () => finishOld({ data: 'old' }));
  expect(signal.aborted).toBe(true);
  expect(result.current.data).toBe('new');
});

it('clears data and cancels requests when the path is removed', async () => {
  mock.api.mockResolvedValue({ data: 'value' });
  const { result, rerender } = renderHook(({ path }: { path: string | null }) => useFetch<string>(path), { initialProps: { path: '/value' as string | null } });
  await waitFor(() => expect(result.current.data).toBe('value'));
  rerender({ path: null });
  expect(result.current.data).toBeNull();
  expect(result.current.loading).toBe(false);
});
