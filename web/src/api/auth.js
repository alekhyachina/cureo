import { apiFetch } from './client.js';

// Mirrors server/routes/user.routes.js

export function signUp({ fullName, email, password }) {
  return apiFetch('/api/signup', {
    method: 'POST',
    body: { fullName, email, password },
  });
}

export function signIn({ email, password }) {
  return apiFetch('/api/signin', {
    method: 'POST',
    body: { email, password },
  });
}

export function getCurrentUser() {
  return apiFetch('/');
}
