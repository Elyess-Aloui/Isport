// page de modification

import { useEffect, useState } from "react";
import { Link, useNavigate, useParams } from "react-router-dom";
import { api } from "../api.js";
import { useAuth } from "../AuthContext.jsx";
import EventForm from "../components/EventForm.jsx";
import ConfirmModal from "../components/ConfirmModal.jsx";

// US-06 : modification | US-07 : annulation
export default function EditEvent() {
  const { id } = useParams();
  const { user } = useAuth();
  const navigate = useNavigate();

  const [event, setEvent] = useState(null);
  const [error, setError] = useState("");
  const [showCancelModal, setShowCancelModal] = useState(false);
  const [cancelling, setCancelling] = useState(false);

  useEffect(() => {
    api
      .getEvent(id)
      .then(setEvent)
      .catch((e) => setError(e.message));
  }, [id]);

  async function handleSubmit(payload) {
    try {
      await api.updateEvent(id, payload);
      navigate("/dashboard", { state: { eventUpdated: true } });
    } catch (e) {
      setError(e.message);
    }
  }

  function handleCancel() {
    setShowCancelModal(true);
  }

  async function handleConfirmCancel() {
    try {
      setCancelling(true);
      await api.cancelEvent(id);
      setShowCancelModal(false);
      navigate("/dashboard", { state: { eventCancelled: true } });
    } catch (e) {
      setError(e.message);
      setShowCancelModal(false);
    } finally {
      setCancelling(false);
    }
  }

  return (
    <div className="page">
      <header className="topbar">
          <Link
            to="/dashboard"
            className="logo small"
            style={{ textDecoration: "none", cursor: "pointer" }}
          >
            iSport
          </Link>        
          <div className="topbar-right">
          <span className="muted">{user?.login}</span>
          <Link to="/dashboard" className="btn-link">
            Retour au tableau de bord
          </Link>
        </div>
      </header>

      <main className="content">
        <h2>Modifier l'événement</h2>

        {error && <div className="alert error">{error}</div>}

        {event ? (
          <>
            <EventForm
              initialValues={event}
              submitLabel="Enregistrer les modifications"
              onSubmit={handleSubmit}
            />

            <button
              type="button"
              className="danger"
              onClick={handleCancel}
            >
              Annuler l'événement
            </button>
          </>
        ) : (
          <p className="muted">Chargement...</p>
        )}
      </main>

      <ConfirmModal
        isOpen={showCancelModal}
        title="Annuler l'événement"
        message="Annuler cet événement ? Cette action est définitive."
        confirmLabel="Confirmer l'annulation"
        cancelLabel="Retour"
        loading={cancelling}
        onConfirm={handleConfirmCancel}
        onCancel={() => !cancelling && setShowCancelModal(false)}
      />
    </div>
  );
}