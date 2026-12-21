import { useEffect, useState } from "react";
import { Link, useParams } from "react-router-dom";
import { api } from "../api.js";
import { useAuth } from "../AuthContext.jsx";
import EventChat from "../components/EventChat.jsx";


const STATUTS = {
  OUVERT: "Ouvert",
  COMPLET: "Complet",
  ANNULE: "Annulé"
};

export default function EventDetails() {
  const { id } = useParams();
  const { user } = useAuth();

  const [event, setEvent] = useState(null);
  const [participants, setParticipants] = useState([]);
  const [loading, setLoading] = useState(true);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [notice, setNotice] = useState("");

  useEffect(() => {
    async function load() {
      try {
        const [e, p] = await Promise.all([
          api.getEvent(id),
          api.getParticipants(id)
        ]);
        setEvent(e);
        setParticipants(p);
      } catch (err) {
        setError(err.message);
      } finally {
        setLoading(false);
      }
    }

    load();
  }, [id]);

  function formatDate(date) {
    if (!date) return "Non disponible";

    return new Date(date).toLocaleString("fr-FR", {
      dateStyle: "full",
      timeStyle: "short"
    });
  }

  // US-12 : rejoindre / US-13 : quitter
  async function handleParticipation(action) {
    setBusy(true);
    setError("");
    setNotice("");

    try {
      const updated =
        action === "join" ? await api.joinEvent(id) : await api.leaveEvent(id);

      setEvent(updated);
      setParticipants(await api.getParticipants(id));
      setNotice(
        action === "join"
          ? "Vous avez rejoint l'événement."
          : "Vous avez quitté l'événement."
      );
    } catch (err) {
      setError(err.message);
      // on recharge pour afficher l'état réel (ex : événement devenu complet entre-temps)
      try {
        setEvent(await api.getEvent(id));
        setParticipants(await api.getParticipants(id));
      } catch {
        /* ignore */
      }
    } finally {
      setBusy(false);
    }
  }

  if (loading) return <p>Chargement...</p>;

  if (!event) return <p className="alert error">{error || "Événement introuvable."}</p>;

  const isOwner = event.createurId === user.id;
  const passe = new Date(event.dateHeure) < new Date();
  const annule = event.statut === "ANNULE";
  const complet = event.participantsCount >= event.maxParticipants;
  const actif = !annule && !passe;

  return (
    <main className="content">
      <Link to="/dashboard" className="btn-link">
        ← Retour aux événements
      </Link>

      <div className="event-details-page">
        <h1>{event.titre}</h1>

        <p>🏅 Sport : {event.sport}</p>
        <p>📅 Date : {formatDate(event.dateHeure)}</p>
        <p>📍 Lieu : {event.lieu}</p>
        <iframe
          title="Carte du lieu"
          width="100%"
          height="260"
          style={{ border: 0, borderRadius: 12, marginTop: 8 }}
          loading="lazy"
          src={`https://maps.google.com/maps?q=${encodeURIComponent(event.lieu)}&output=embed`}
        />
        <p>👤 Organisateur : {event.createurLogin}</p>

        <h3>Description</h3>
        <p>{event.description || "Aucune description disponible."}</p>

        {notice && <div className="alert success">{notice}</div>}
        {error && <div className="alert error">{error}</div>}

        {/* 1. Compteur + statut */}
        <div className="participation-box">
          <span>
            👥 Participants : {event.participantsCount} / {event.maxParticipants}
          </span>
          <span className={`badge ${event.statut.toLowerCase()}`}>
            {STATUTS[event.statut] || event.statut}
          </span>
        </div>

        {/* 2. Bouton selon l'état (US-12, US-13, US-14) */}
        <div className="participation-action">
          {isOwner && actif && (
            <p className="muted">Vous êtes l'organisateur de cet événement.</p>
          )}

          {!isOwner && actif && event.joined && (
            <button
              className="btn-small danger-outline"
              disabled={busy}
              onClick={() => handleParticipation("leave")}
            >
              Quitter
            </button>
          )}

          {!isOwner && actif && !event.joined && !complet && (
            <button
              className="btn-small btn-join"
              disabled={busy}
              onClick={() => handleParticipation("join")}
            >
              Rejoindre
            </button>
          )}

          {!isOwner && actif && !event.joined && complet && (
            <p className="muted">Événement complet</p>
          )}

          {annule && <p className="muted">Cet événement est annulé.</p>}
          {!annule && passe && <p className="muted">Cet événement est terminé.</p>}
        </div>

        {/* 3. Liste des joueurs inscrits */}
        <div className="participants-list">
          <h3>Joueurs inscrits</h3>

          {participants.length === 0 ? (
            <p className="muted">Aucun joueur inscrit pour le moment.</p>
          ) : (
            participants.map((p) => (
              <div key={p.id} className="participant">
                <span className="avatar">{p.login.slice(0, 2).toUpperCase()}</span>
                <span>{p.login}</span>
              </div>
            ))
          )}
        </div>

        {/* 4. Discussion (organisateur + joueurs inscrits) */}
        {(isOwner || event.joined) ? (
          <EventChat eventId={id} user={user} isOwner={isOwner} closed={annule} />
        ) : (
          <p className="muted chat-locked">
            🔒 Rejoignez l'événement pour accéder à la discussion.
          </p>
        )}
      </div>
    </main>
  );
}