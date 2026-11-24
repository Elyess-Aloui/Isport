          //carte d’un événement avec ses boutons

import { Link } from "react-router-dom";

const STATUTS = { OUVERT: "Ouvert", COMPLET: "Complet", ANNULE: "Annulé" };

function formatDate(iso) {
  return new Date(iso).toLocaleString("fr-FR", { dateStyle: "full", timeStyle: "short" });
}

// Carte d'evenement. Les actions (modifier / annuler / supprimer) ne sont affichees que si onCancel/onDelete sont fournis.
export default function EventCard({ event, isOwner, onCancel, onDelete }) {
  const passe = new Date(event.dateHeure) < new Date();
  const modifiable = isOwner && event.statut !== "ANNULE" && !passe;

  return (
    <article className={`event-card ${event.statut === "ANNULE" ? "cancelled" : ""}`}>
      <div className="event-head">
        <h3>{event.titre}</h3>
        <span className={`badge ${event.statut.toLowerCase()}`}>{STATUTS[event.statut]}</span>
      </div>
      <p className="event-meta">
        {event.sport} · {formatDate(event.dateHeure)}
      </p>
      <p className="event-meta">📍 {event.lieu} · max {event.maxParticipants} participants</p>
      {event.description && <p className="event-desc">{event.description}</p>}
      <p className="muted small">Organisé par {event.createurLogin}{passe ? " · terminé" : ""}</p>

      {isOwner && (
        <div className="event-actions">
          {modifiable && <Link to={`/events/${event.id}/edit`} className="btn-small">Modifier</Link>}
          {modifiable && <button className="btn-small warn" onClick={() => onCancel(event)}>Annuler</button>}
          <button className="btn-small danger-outline" onClick={() => onDelete(event)}>Supprimer</button>
        </div>
      )}
    </article>
  );
}
