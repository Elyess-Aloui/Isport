
import { Link } from "react-router-dom";

const STATUTS = {
  OUVERT: "Ouvert",
  COMPLET: "Complet",
  ANNULE: "Annulé"
};

const SPORT_IMAGES = {
  football:
    "https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=900&auto=format&fit=crop",
  basketball:
    "https://images.unsplash.com/photo-1546519638-68e109498ffc?w=900&auto=format&fit=crop",
  tennis:
    "https://images.unsplash.com/photo-1622279457486-62dcc4a431d6?w=900&auto=format&fit=crop",
  volleyball:
    "https://images.unsplash.com/photo-1592656094267-764a45160876?w=900&auto=format&fit=crop"
};

const DEFAULT_IMAGE =
  "https://images.unsplash.com/photo-1461896836934-ffe607ba8211?w=900&auto=format&fit=crop";

function getSportImage(sport) {
  const name = (sport || "").toLowerCase();

  if (name.includes("football")) return SPORT_IMAGES.football;
  if (name.includes("basket") || name.includes("basquet")) return SPORT_IMAGES.basketball;
  if (name.includes("tennis")) return SPORT_IMAGES.tennis;
  if (name.includes("volley")) return SPORT_IMAGES.volleyball;

  return DEFAULT_IMAGE;
}

function formatDate(iso) {
  if (!iso) return "Date non disponible";

  const date = new Date(iso);

  if (Number.isNaN(date.getTime())) return "Date non disponible";

  return date.toLocaleString("fr-FR", {
    dateStyle: "medium",
    timeStyle: "short"
  });
}

export default function EventCard({
  event,
  isOwner,
  onCancel,
  onDelete
}) {
  const passe = new Date(event.dateHeure) < new Date();

  const modifiable =
    isOwner && event.statut !== "ANNULE" && !passe;

  return (
    <article className={`event-card ${event.statut === "ANNULE" ? "cancelled" : ""}`}>

      <div className="event-card-image">
        <img
          src={getSportImage(event.sport)}
          alt={`Match de ${event.sport || "sport"}`}
          onError={(e) => {
            e.currentTarget.onerror = null;
            e.currentTarget.src = DEFAULT_IMAGE;
          }}
        />

        <span className="sport-label">
          {event.sport || "Sport"}
        </span>
      </div>

      <div className="event-card-content">

        <div className="event-head">
          <h3>{event.titre}</h3>

          <span className={`badge ${(event.statut || "").toLowerCase()}`}>
            {STATUTS[event.statut] || event.statut}
          </span>
        </div>

        <div className="event-details">
          <p>📅 <span>{formatDate(event.dateHeure)}</span></p>
          <p>📍 <span>{event.lieu}</span></p>
         <p>👥 <span>Participants : {event.participantsCount} / {event.maxParticipants}</span></p>
        </div>

        {event.description && (
          <p className="event-desc">{event.description}</p>
        )}
        <div className="event-actions">
  <Link
    to={`/events/${event.id}`}
    className="btn-small"
  >
    Voir les détails
  </Link>
</div>




















        <p className="muted small">
          Organisé par {event.createurLogin}
          {passe ? " · Terminé" : ""}
        </p>

        {isOwner && (
          <div className="event-actions">

            {modifiable && (
              <Link
                to={`/events/${event.id}/edit`}
                className="btn-small"
              >
                Modifier
              </Link>
            )}

            {modifiable && (
              <button
                className="btn-small warn"
                onClick={() => onCancel?.(event)}
              >
                Annuler
              </button>
            )}

            <button
              className="btn-small danger-outline"
              onClick={() => onDelete?.(event)}
            >
              Supprimer
            </button>

          </div>
        )}

      </div>
    </article>
  );
}
