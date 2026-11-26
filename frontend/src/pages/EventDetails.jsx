
import { useEffect, useState } from "react";
import { Link, useParams } from "react-router-dom";
import { api } from "../api.js";

const STATUTS = {
  OUVERT: "Ouvert",
  COMPLET: "Complet",
  ANNULE: "Annulé"
};

export default function EventDetails() {
  const { id } = useParams();

  const [event, setEvent] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  useEffect(() => {
    async function loadEvent() {
      try {
        const data = await api.getEvent(id);
        setEvent(data);
      } catch (e) {
        setError(e.message);
      } finally {
        setLoading(false);
      }
    }

    loadEvent();
  }, [id]);

  function formatDate(date) {
    if (!date) return "Non disponible";

    return new Date(date).toLocaleString("fr-FR", {
      dateStyle: "full",
      timeStyle: "short"
    });
  }

  if (loading) return <p>Chargement...</p>;

  if (error) return <p className="alert error">{error}</p>;

  if (!event) return <p>Événement introuvable.</p>;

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
        <p>👤 Organisateur : {event.createurLogin}</p>
        <p>👥 Maximum : {event.maxParticipants} participants</p>

        <p>
          Statut : {STATUTS[event.statut] || event.statut}
        </p>

        <h3>Description</h3>
        <p>{event.description || "Aucune description disponible."}</p>
      </div>
    </main>
  );
}
