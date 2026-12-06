        //page de création

import { Link, useNavigate } from "react-router-dom";
import { api } from "../api.js";
import EventForm from "../components/EventForm.jsx";

// US-05 : creation d'un evenement
export default function CreateEvent() {
  const navigate = useNavigate();

  async function handleSubmit(payload) {
    await api.createEvent(payload);
    navigate("/dashboard", { state: { eventCreated: true } });
  }

  return (
    <div className="dashboard">
      <header className="topbar">
      <Link
        to="/dashboard"
        className="logo small"
        style={{ textDecoration: "none", cursor: "pointer" }}
      >
        iSport
      </Link>        
      <Link to="/dashboard">← Retour</Link>
      </header>
      <main className="content">
        <h2>Créer un événement</h2>
        <EventForm submitLabel="Créer l'événement" onSubmit={handleSubmit} />
      </main>
    </div>
  );
}
