import { useCallback, useEffect, useRef, useState } from 'react';
import { api } from '../services/api';

export function useFetch<T>(path: string | null) {
  const [data, setData] = useState<T | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(Boolean(path));
  const request = useRef<AbortController | null>(null);

  const reload = useCallback(async () => {
    request.current?.abort();
    if (!path) return;
    const controller = new AbortController();
    request.current = controller;
    setLoading(true);
    setError(null);
    try {
      const res = await api<T>(path, { signal: controller.signal });
      if (!controller.signal.aborted) setData(res.data);
    } catch (err) {
      if (!controller.signal.aborted) setError(err instanceof Error ? err.message : 'Request failed');
    } finally {
      if (!controller.signal.aborted) setLoading(false);
    }
  }, [path]);

  useEffect(() => {
    setData(null);
    setError(null);
    setLoading(Boolean(path));
    void reload();
    return () => request.current?.abort();
  }, [path, reload]);

  return { data, error, loading, reload, setData };
}
