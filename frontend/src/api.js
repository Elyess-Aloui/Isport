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

async function upload(path, formData) {
  const headers = {};
  const token = getToken();
  if (token) headers.Authorization = `Bearer ${token}`;
  const res = await fetch(`/api${path}`, { method: "POST", headers, body: formData });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(data.message || "Une erreur est survenue");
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
  // Participation (US-12, US-13)
  joinEvent: (id) => request(`/events/${id}/join`, { method: "POST" }),
  leaveEvent: (id) => request(`/events/${id}/join`, { method: "DELETE" }),
  getParticipants: (id) => request(`/events/${id}/participants`),
  // Discussion (SCRUM1-17)
  getMessages: (id) => request(`/events/${id}/messages`),
  sendMessage: (id, contenu) => request(`/events/${id}/messages`, { method: "POST", body: { contenu } }),
  deleteMessage: (id, messageId) => request(`/events/${id}/messages/${messageId}`, { method: "DELETE" }),

  forgotPassword: (payload) =>
    request("/auth/forgot-password", { method: "POST", body: payload }),
  resetPassword: (payload) =>
    request("/auth/reset-password", { method: "POST", body: payload }),

  // Profil (US-18 a US-22)
  getProfile: () => request("/profile"),
  updateProfile: (payload) => request("/profile", { method: "PUT", body: payload }),
  changePassword: (payload) => request("/profile/password", { method: "PUT", body: payload }),
  getProfileStats: () => request("/profile/stats"),
  getProfileHistory: () => request("/profile/history"),
  uploadPhoto: (file) => {
    const formData = new FormData();
    formData.append("file", file);
    return upload("/profile/photo", formData);
  },
  removePhoto: () => request("/profile/photo", { method: "DELETE" }),
    // Notifications (US-16, US-17)
  getNotifications: () => request("/notifications"),
  getUnreadCount: () => request("/notifications/unread-count"),
  markNotificationRead: (id) => request(`/notifications/${id}/read`, { method: "PATCH" }),
  markAllNotificationsRead: () => request("/notifications/read-all", { method: "PATCH" }),
};