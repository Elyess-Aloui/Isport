import { useEffect, useRef, useState } from "react";
import { api } from "../api.js";

const REFRESH_MS = 5000; // rafraichissement automatique toutes les 5 secondes

export default function EventChat({ eventId, user, isOwner, closed }) {
  const [messages, setMessages] = useState([]);
  const [text, setText] = useState("");
  const [sending, setSending] = useState(false);
  const [error, setError] = useState("");
  const listRef = useRef(null);
  const lastCount = useRef(0);

  // Chargement initial + rafraichissement periodique
  useEffect(() => {
    let active = true;

    async function load() {
      try {
        const data = await api.getMessages(eventId);
        if (active) setMessages(data);
      } catch (err) {
        if (active) setError(err.message);
      }
    }

    load();
    const timer = setInterval(load, REFRESH_MS);
    return () => {
      active = false;
      clearInterval(timer);
    };
  }, [eventId]);

  // Defilement vers le bas seulement quand un nouveau message arrive
  useEffect(() => {
    if (messages.length > lastCount.current && listRef.current) {
      listRef.current.scrollTop = listRef.current.scrollHeight;
    }
    lastCount.current = messages.length;
  }, [messages]);

  async function handleSend(e) {
    e.preventDefault();
    const contenu = text.trim();
    if (!contenu) return;

    setSending(true);
    setError("");
    try {
      const created = await api.sendMessage(eventId, contenu);
      setMessages((prev) => [...prev, created]);
      setText("");
    } catch (err) {
      setError(err.errors?.contenu || err.message);
    } finally {
      setSending(false);
    }
  }

  async function handleDelete(messageId) {
    if (!window.confirm("Supprimer ce message ?")) return;
    try {
      await api.deleteMessage(eventId, messageId);
      setMessages((prev) => prev.filter((m) => m.id !== messageId));
    } catch (err) {
      setError(err.message);
    }
  }

  function formatTime(date) {
    return new Date(date).toLocaleString("fr-FR", {
      day: "2-digit",
      month: "2-digit",
      hour: "2-digit",
      minute: "2-digit"
    });
  }

  return (
    <div className="chat">
      <h3>💬 Discussion</h3>

      <div className="chat-messages" ref={listRef}>
        {messages.length === 0 ? (
          <p className="muted">Aucun message pour le moment. Lancez la discussion !</p>
        ) : (
          messages.map((m) => {
            const mine = m.auteurId === user.id;
            return (
              <div key={m.id} className={`chat-message ${mine ? "mine" : ""}`}>
                <div className="chat-bubble">
                  <div className="chat-meta">
                    <strong>{m.auteurLogin}</strong>
                    {m.organisateur && <span className="chat-tag">Organisateur</span>}
                    <span className="chat-time">{formatTime(m.createdAt)}</span>
                  </div>
                  <p>{m.contenu}</p>
                  {(mine || isOwner) && (
                    <button
                      type="button"
                      className="chat-delete"
                      title="Supprimer"
                      onClick={() => handleDelete(m.id)}
                    >
                      Supprimer
                    </button>
                  )}
                </div>
              </div>
            );
          })
        )}
      </div>

      {error && <div className="alert error">{error}</div>}

      {closed ? (
        <p className="muted">La discussion est fermée : l'événement est annulé.</p>
      ) : (
        <form className="chat-form" onSubmit={handleSend}>
          <input
            type="text"
            value={text}
            maxLength={500}
            placeholder="Écrire un message..."
            onChange={(e) => setText(e.target.value)}
          />
          <button type="submit" disabled={sending || !text.trim()}>
            Envoyer
          </button>
        </form>
      )}
    </div>
  );
}
