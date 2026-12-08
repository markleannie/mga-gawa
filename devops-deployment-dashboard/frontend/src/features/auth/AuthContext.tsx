import { createContext, useContext, useEffect, useMemo, useState } from 'react';
import type { User } from '../../types';
import { login as loginRequest, logout as logoutRequest, me } from '../../services/api';

interface AuthState {
  user: User | null;
  loading: boolean;
  login: (email: string, password: string, code?: string) => Promise<void>;
  logout: () => Promise<void>;
  refresh: () => Promise<void>;
}

const AuthContext = createContext<AuthState | undefined>(undefined);

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    me()
      .then((res) => setUser(res.data as User))
      .catch(() => setUser(null))
      .finally(() => setLoading(false));
  }, []);

  const value = useMemo<AuthState>(
    () => ({
      user,
      loading,
      login: async (email, password, code) => {
        const res = await loginRequest(email, password, code);
        setUser(res.data as User);
      },
      refresh: async () => {
        const res = await me();
        setUser(res.data as User);
      },
      logout: async () => {
        await logoutRequest();
        setUser(null);
      },
    }),
    [user, loading],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) {
    throw new Error('useAuth must be used within AuthProvider');
  }
  return ctx;
}
