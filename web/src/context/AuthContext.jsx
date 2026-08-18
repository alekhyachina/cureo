import { createContext, useContext, useEffect, useState, useCallback } from 'react';
import { getCurrentUser } from '../api/auth.js';
import { getToken, setToken as persistToken } from '../api/client.js';

const AuthContext = createContext(null);

export function AuthProvider({ children }) {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);

  const loadUser = useCallback(async () => {
    const token = getToken();
    if (!token) {
      setUser(null);
      setLoading(false);
      return;
    }
    try {
      const data = await getCurrentUser();
      setUser(data);
    } catch {
      persistToken('');
      setUser(null);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadUser();
  }, [loadUser]);

  // apiFetch emits this whenever the server rejects the token (401). Without
  // it, loadUser's catch was the ONLY place a bad token got cleared, and that
  // runs once on mount — so a token revoked or expired mid-session left the
  // user on a page where every request failed with no way back to /login.
  useEffect(() => {
    function handleUnauthorized() {
      setUser(null);
    }
    window.addEventListener('cureo:unauthorized', handleUnauthorized);
    return () => window.removeEventListener('cureo:unauthorized', handleUnauthorized);
  }, []);

  function login(token, userData) {
    persistToken(token);
    setUser(userData);
  }

  function logout() {
    persistToken('');
    setUser(null);
  }

  return (
    <AuthContext.Provider value={{ user, loading, login, logout, refresh: loadUser }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used within AuthProvider');
  return ctx;
}
