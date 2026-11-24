        //liste des événements



import { useCallback, useEffect, useState } from "react";
import { Link, useLocation, useNavigate } from "react-router-dom";
import { api } from "../api.js";
import { useAuth } from "../AuthContext.jsx";
import EventCard from "../components/EventCard.jsx";

// Tableau de bord : mes evenements (avec actions) + evenements a venir
export default function Dashboard() {
  const { user, logout } = useAuth();
  const navigate = useNavigate();
  const location = useLocation();
  const [mine, setMine] = useState([]);
  const [upcoming, setUpcoming] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [notice, setNotice] = useState("");

  const load = useCallback(async () => {
    try {
      const [m, u] = await Promise.all([api.myEvents(), api.listEvents()]);
      setMine(m);
      setUpcoming(u.filter((e) => e.createurId !== user.id));
      setError("");
    } catch (e) {
      setError(e.message);
    } finally {
      setLoading(false);
    }
  }, [user.id]);

  useEffect(() => { load(); }, [load]);

  // Message apres creation / modification / annulation (envoye par navigate)
  useEffect(() => {
    const s = location.state || {};
    if (s.eventCreated) setNotice("Événement créé avec succès.");
    else if (s.eventUpdated) setNotice("Événement modifié.");
    else if (s.eventCancelled) setNotice("Événement annulé.");
  }, [location.state]);

  async function handleCancel(event) {
    if (!window.confirm(`Annuler « ${event.titre} » ?`)) return;
    try {
      await api.cancelEvent(event.id);
      setNotice("Événement annulé.");
      load();
    } catch (e) { setError(e.message); }
  }

  async function handleDelete(event) {
    if (!window.confirm(`Supprimer définitivement « ${event.titre} » ?`)) return;
    try {
      await api.deleteEvent(event.id);
      setNotice("Événement supprimé.");
      load();
    } catch (e) { setError(e.message); }
  }

  async function handleLogout() {
    await logout();
    navigate("/login", { replace: true });
  }

  return (
    <div className="dashboard">
      <header className="topbar">
        <span className="logo small">iSport</span>
        <div className="topbar-right">
          <span className="muted">{user.login}</span>
          <button className="secondary" onClick={handleLogout}>Se déconnecter</button>
        </div>
      </header>

      <main className="content">
        <div className="section-head">
          <h2>Bienvenue, {user.login} !</h2>
          <Link to="/events/new" className="btn-link">+ Créer un événement</Link>
        </div>

        {notice && <div className="alert success">{notice}</div>}
        {error && <div className="alert error">{error}</div>}

        <h2 className="section-title">Mes événements</h2>
        {loading ? <p className="muted">Chargement...</p> : mine.length === 0 ? (
          <p className="muted">Vous n'avez pas encore créé d'événement.</p>
        ) : (
          <div className="event-list">
            {mine.map((e) => (
              <EventCard key={e.id} event={e} isOwner onCancel={handleCancel} onDelete={handleDelete} />
            ))}
          </div>
        )}

        <h2 className="section-title">Événements à venir</h2>
        {!loading && upcoming.length === 0 ? (
          <p className="muted">Aucun événement à venir pour le moment.</p>
        ) : (
          <div className="event-list">
            {upcoming.map((e) => <EventCard key={e.id} event={e} isOwner={false} />)}
          </div>
        )}
      </main>
    </div>
  );
}
