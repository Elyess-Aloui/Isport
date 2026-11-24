        //page de modification



import { useEffect, useState } from "react";
import { Link, useNavigate, useParams } from "react-router-dom";
import { api } from "../api.js";
import { useAuth } from "../AuthContext.jsx";
import EventForm from "../components/EventForm.jsx";

// US-06 : modification | US-07 : annulation (reservees a l'organisateur)
export default function EditEvent() {
  const { id } = useParams();
  const { user } = useAuth();
  const navigate = useNavigate();
  const [event, setEvent] = useState(null);
  const [error, setError] = useState("");

  useEffect(() => {
    api.getEvent(id).then(setEvent).catch((e) => setError(e.message));
  }, [id]);

  async function handleSubmit(payload) {
    await api.updateEvent(id, payload);
    navigate("/dashboard", { state: { eventUpdated: true } });
  }

  async function handleCancel() {
    if (!window.confirm("Annuler cet événement ? Cette action est définitive.")) return;
    try {
      await api.cancelEvent(id);
      navigate("/dashboard", { state: { eventCancelled: true } });
    } catch (e) {
      setError(e.message);
    }
  }

  let body;
  if (error && !event) body = <div className="alert error">{error}</div>;
  else if (!event) body = <p className="muted">Chargement...</p>;
  else if (event.createurId !== user.id) body = <div className="alert error">Seul l'organisateur peut modifier cet événement.</div>;
  else if (event.statut === "ANNULE") body = <div className="alert error">Cet événement est annulé.</div>;
  else {
    const [date, heure] = event.dateHeure.split("T");
    body = (
      <>
        {error && <div className="alert error">{error}</div>}
        <EventForm
          initial={{
            titre: event.titre, sport: event.sport, description: event.description || "",
            date, heure: heure.slice(0, 5), lieu: event.lieu, maxParticipants: event.maxParticipants,
          }}
          submitLabel="Enregistrer les modifications"
          onSubmit={handleSubmit}
        />
        <button className="danger" onClick={handleCancel}>Annuler l'événement</button>
      </>
    );
  }

  return (
    <div className="dashboard">
      <header className="topbar">
        <span className="logo small">iSport</span>
        <Link to="/dashboard">← Retour</Link>
      </header>
      <main className="content">
        <h2>Modifier l'événement</h2>
        {body}
      </main>
    </div>
  );
}
