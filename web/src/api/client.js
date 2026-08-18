export const API_URL = import.meta.env.VITE_API_URL || 'http://localhost:8000';

const TOKEN_KEY = 'cureo_token';

export function getToken() {
  return localStorage.getItem(TOKEN_KEY) || '';
}

export function setToken(token) {
  if (token) {
    localStorage.setItem(TOKEN_KEY, token);
  } else {
    localStorage.removeItem(TOKEN_KEY);
  }
}

class ApiError extends Error {
  constructor(message, status) {
    super(message);
    this.status = status;
  }
}

// Wraps fetch with the x-auth-token header, JSON handling, and a hard
// timeout so an unreachable backend (or a stuck Redis/worker) fails
// with a clear message instead of hanging the UI forever.
export async function apiFetch(path, { method = 'GET', body, timeoutMs = 15000 } = {}) {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);

  let res;
  try {
    res = await fetch(`${API_URL}${path}`, {
      method,
      headers: {
        'Content-Type': 'application/json',
        ...(getToken() ? { 'x-auth-token': getToken() } : {}),
      },
      body: body !== undefined ? JSON.stringify(body) : undefined,
      signal: controller.signal,
    });
  } catch (err) {
    clearTimeout(timer);
    if (err.name === 'AbortError') {
      throw new ApiError(
        `Request to ${path} timed out. Is the Cureo server running at ${API_URL}?`,
        0,
      );
    }
    // Log the underlying error rather than discarding it: a CORS rejection and
    // a mixed-content block both surface here, and "is it running?" is actively
    // misleading advice for either.
    console.error(`[api] ${method} ${path} failed:`, err);
    throw new ApiError(`Could not reach the server at ${API_URL}. Is it running?`, 0);
  }

  // The timer is cleared only AFTER the body is read. fetch() resolves as soon
  // as response headers arrive, so clearing it in a finally around fetch alone
  // left a server that sent headers then stalled able to hang the UI forever —
  // which is exactly what the comment above claims cannot happen.
  let data;
  try {
    const isJson = res.headers.get('content-type')?.includes('application/json');
    data = isJson ? await res.json().catch(() => null) : await res.text();
  } catch (err) {
    if (err.name === 'AbortError') {
      throw new ApiError(`Response from ${path} stalled. Is the Cureo server healthy?`, 0);
    }
    throw new ApiError(`Malformed response from ${path}.`, res.status);
  } finally {
    clearTimeout(timer);
  }

  if (!res.ok) {
    // A rejected token mid-session used to leave the user on a broken page
    // forever: AuthContext only clears a bad token at boot. Clear it here so
    // ProtectedRoute sends them to /login on the next render.
    if (res.status === 401) {
      setToken('');
      window.dispatchEvent(new CustomEvent('cureo:unauthorized'));
    }
    const message =
      (data && (data.msg || data.error || data.message)) ||
      (typeof data === 'string' && data) ||
      `Request failed (${res.status})`;
    throw new ApiError(message, res.status);
  }

  return data;
}

export { ApiError };
