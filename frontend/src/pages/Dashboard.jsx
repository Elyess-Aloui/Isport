
import { useCallback, useEffect, useState } from "react";
import { Link, useLocation, useNavigate } from "react-router-dom";
import { api } from "../api.js";
import { useAuth } from "../AuthContext.jsx";
import EventCard from "../components/EventCard.jsx";

export default function Dashboard() {
  const { user, logout } = useAuth();
  const navigate = useNavigate();
  const location = useLocation();

  const [mine, setMine] = useState([]);
  const [upcoming, setUpcoming] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [notice, setNotice] = useState("");

  // Filtres de recherche
  const [search, setSearch] = useState("");
  const [sport, setSport] = useState("");
  const [lieu, setLieu] = useState("");
  const [date, setDate] = useState("");
  const [statut, setStatut] = useState("");

  const load = useCallback(async () => {
    try {
      const [m, u] = await Promise.all([
  api.myEvents(),
  api.listEvents()
]);

console.log("Tous les événements API :", u);

setMine(m);
setUpcoming(u);
      setError("");
    } catch (e) {
      setError(e.message);
    } finally {
      setLoading(false);
    }
  }, [user.id]);

  useEffect(() => {
    load();
  }, [load]);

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
    } catch (e) {
      setError(e.message);
    }
  }

  async function handleDelete(event) {
    if (!window.confirm(`Supprimer définitivement « ${event.titre} » ?`)) return;

    try {
      await api.deleteEvent(event.id);
      setNotice("Événement supprimé.");
      load();
    } catch (e) {
      setError(e.message);
    }
  }

  async function handleLogout() {
    await logout();
    navigate("/login", { replace: true });
  }

  // Recherche et filtrage des événements
  const filteredEvents = upcoming.filter((event) => {
    const texte = search.trim().toLowerCase();

    const matchSearch =
      !texte ||
      event.titre?.toLowerCase().includes(texte) ||
      event.sport?.toLowerCase().includes(texte) ||
      event.lieu?.toLowerCase().includes(texte);

    const matchSport = !sport || event.sport === sport;

    const matchLieu =
      !lieu || event.lieu?.toLowerCase().includes(lieu.toLowerCase());

    const matchDate =
      !date || event.dateHeure?.startsWith(date);

    const matchStatut =
      !statut || event.statut === statut;

    return matchSearch && matchSport && matchLieu && matchDate && matchStatut;
  });
console.log("Événements reçus :", upcoming);
  const sports = [...new Set(upcoming.map((e) => e.sport).filter(Boolean))];

  function resetFilters() {
    setSearch("");
    setSport("");
    setLieu("");
    setDate("");
    setStatut("");
  }

  return (
    <div className="dashboard">
      <header className="topbar">
        <span className="logo small">iSport</span>

        <div className="topbar-right">
          <span className="muted">{user.login}</span>
          <button className="secondary" onClick={handleLogout}>
            Se déconnecter
          </button>
        </div>
      </header>

      <main className="content">
        <div className="section-head">
          <h2>Bienvenue, {user.login} !</h2>
          <Link to="/events/new" className="btn-link">
            + Créer un événement
          </Link>
        </div>

        {notice && <div className="alert success">{notice}</div>}
        {error && <div className="alert error">{error}</div>}

        <h2 className="section-title">Mes événements</h2>

        {loading ? (
          <p className="muted">Chargement...</p>
        ) : mine.length === 0 ? (
          <p className="muted">
            Vous n'avez pas encore créé d'événement.
          </p>
        ) : (
          <div className="event-list">
            {mine.map((e) => (
              <EventCard
                key={e.id}
                event={e}
                isOwner
                onCancel={handleCancel}
                onDelete={handleDelete}
              />
            ))}
          </div>
        )}

        <h2 className="section-title">Événements à venir</h2>

        <div className="filters">
          <h3>Rechercher un événement</h3>

          <input
            type="text"
            placeholder="Rechercher par titre ou sport..."
            value={search}
            onChange={(e) => setSearch(e.target.value)}
          />

          <div className="filter-row">
            <select value={sport} onChange={(e) => setSport(e.target.value)}>
              <option value="">Tous les sports</option>
              {sports.map((s) => (
                <option key={s} value={s}>{s}</option>
              ))}
            </select>

            <input
              type="text"
              placeholder="Lieu..."
              value={lieu}
              onChange={(e) => setLieu(e.target.value)}
            />
          </div>

          <div className="filter-row">
            <input
              type="date"
              value={date}
              onChange={(e) => setDate(e.target.value)}
            />

            <select
              value={statut}
              onChange={(e) => setStatut(e.target.value)}
            >
              <option value="">Tous les statuts</option>
              <option value="OUVERT">Ouvert</option>
              <option value="COMPLET">Complet</option>
            </select>
          </div>

          <button type="button" className="reset-button" onClick={resetFilters}>
  Réinitialiser les filtres
</button>
        </div>

        <p className="muted results-count">
          {filteredEvents.length} événement(s) trouvé(s)
        </p>

        {loading ? (
          <p className="muted">Chargement...</p>
        ) : filteredEvents.length === 0 ? (
          <p className="muted">
            Aucun événement ne correspond à votre recherche.
          </p>
        ) : (
          <div className="event-list">
            {filteredEvents.map((e) => (
              <EventCard
                key={e.id}
                event={e}
                isOwner={false}
              />
            ))}
          </div>
        )}
      </main>
    </div>
  );
}
