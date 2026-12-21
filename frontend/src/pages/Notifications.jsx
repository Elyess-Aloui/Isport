import { useCallback, useEffect, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { api } from "../api.js";
import { useAuth } from "../AuthContext.jsx";
import NotificationBell from "../components/NotificationBell.jsx";
import UserPill from "../components/UserPill.jsx";

const TYPES = {
  NOUVEAU_MESSAGE: "Nouveau message",
  EVENEMENT_MODIFIE: "Événement modifié",
  EVENEMENT_ANNULE: "Événement annulé",
};

function formatDateTime(date) {
  return new Date(date).toLocaleString("fr-FR", { dateStyle: "medium", timeStyle: "short" });
}

// US-16 : liste de mes notifications
export default function Notifications() {
  const { user, logout } = useAuth();
  const navigate = useNavigate();

  const [items, setItems] = useState(null);
  const [error, setError] = useState("");

  const load = useCallback(() => {
    return api
      .getNotifications()
      .then(setItems)
      .catch((e) => setError(e.message));
  }, []);

  useEffect(() => {
    load();
  }, [load]);

  // prévient la cloche pour qu'elle remette son compteur à jour
  function refreshBell() {
    window.dispatchEvent(new Event("notifications-changed"));
  }

  async function handleLogout() {
    await logout();
    navigate("/login", { replace: true });
  }

  // clic sur une notification : on la marque comme lue puis on ouvre l'événement
  async function handleOpen(n) {
    if (!n.lu) {
      try {
        await api.markNotificationRead(n.id);
        refreshBell();
      } catch {
        /* pas bloquant */
      }
    }
    navigate(`/events/${n.eventId}`);
  }

  async function handleReadAll() {
    setError("");
    try {
      await api.markAllNotificationsRead();
      await load();
      refreshBell();
    } catch (err) {
      setError(err.message);
    }
  }

  const unread = items ? items.filter((n) => !n.lu).length : 0;

  return (
    <div className="dashboard">
      <header className="topbar">
        <Link to="/dashboard" className="logo small" style={{ textDecoration: "none" }}>
          iSport
        </Link>
        <div className="topbar-right">
          <NotificationBell />
          <UserPill login={user.login} />
          <button className="secondary" onClick={handleLogout}>
            Se déconnecter
          </button>
        </div>
      </header>

      <main className="content">
        <Link to="/dashboard" className="btn-link">
          ← Retour aux événements
        </Link>

        <div className="notif-head">
          <h2 className="section-title">Notifications</h2>
          {unread > 0 && (
            <button type="button" className="btn-small" onClick={handleReadAll}>
              Tout marquer comme lu ({unread})
            </button>
          )}
        </div>

        {error && <div className="alert error notif-wide">{error}</div>}
        {!items && !error && <p className="muted">Chargement...</p>}

        {items && items.length === 0 && (
          <p className="muted">Aucune notification pour le moment.</p>
        )}

        {items && items.length > 0 && (
          <div className="notif-list">
            {items.map((n) => (
              <button
                key={n.id}
                type="button"
                className={`notif-item ${n.lu ? "" : "unread"}`}
                onClick={() => handleOpen(n)}
              >
                <span className={`notif-dot ${n.lu ? "read" : ""}`} aria-hidden="true" />
                <span className="notif-text">
                  <span className="badge">{TYPES[n.type] || n.type}</span>
                  <strong>{n.message}</strong>
                  <small className="muted">{formatDateTime(n.createdAt)}</small>
                </span>
              </button>
            ))}
          </div>
        )}
      </main>
    </div>
  );
}