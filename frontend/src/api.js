// Appels vers le backend Spring Boot (proxy Vite : /api -> http://localhost:8080)
const TOKEN_KEY = "isport_token";

export const getToken = () => localStorage.getItem(TOKEN_KEY);
export const setToken = (token) => localStorage.setItem(TOKEN_KEY, token);
export const clearToken = () => localStorage.removeItem(TOKEN_KEY);

async function request(path, { method = "GET", body } = {}) {
  const headers = { "Content-Type": "application/json" };
  const token = getToken();
  if (token) headers.Authorization = `Bearer ${token}`; // US-04 : JWT envoye a chaque requete

  const res = await fetch(`/api${path}`, {
    method,
    headers,
    body: body ? JSON.stringify(body) : undefined,
  });

  if (res.status === 204) return null;

  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    const error = new Error(data.message || "Une erreur est survenue");
    error.status = res.status;
    error.errors = data.errors || {};
    throw error;
  }
  return data;
}

export const api = {
  register: (payload) => request("/auth/register", { method: "POST", body: payload }),
  login: (payload) => request("/auth/login", { method: "POST", body: payload }),
  me: () => request("/auth/me"),
  logout: () => request("/auth/logout", { method: "POST" }),
  // Evenements (US-05, US-06, US-07)
  createEvent: (payload) => request("/events", { method: "POST", body: payload }),
  listEvents: () => request("/events"),
  myEvents: () => request("/events/mine"),
  deleteEvent: (id) => request(`/events/${id}`, { method: "DELETE" }),
  getEvent: (id) => request(`/events/${id}`),
  updateEvent: (id, payload) => request(`/events/${id}`, { method: "PUT", body: payload }),
  cancelEvent: (id) => request(`/events/${id}/cancel`, { method: "PATCH" }),
};