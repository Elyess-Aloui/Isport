import { useEffect, useRef, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { api } from "../api.js";
import { useAuth } from "../AuthContext.jsx";
import UserPill from "../components/UserPill.jsx";
import NotificationBell from "../components/NotificationBell.jsx";

const ROLES = { JOUEUR: "Joueur" };
const STATUTS = { OUVERT: "Ouvert", COMPLET: "Complet", ANNULE: "Annulé" };
const ROLES_EVENT = { ORGANISATEUR: "Organisateur", PARTICIPANT: "Participant" };

const TABS = [
  { id: "infos", label: "Informations" },
  { id: "securite", label: "Mot de passe" },
  { id: "stats", label: "Statistiques" },
  { id: "historique", label: "Historique" },
];

function formatDate(date) {
  return new Date(date).toLocaleDateString("fr-FR", { dateStyle: "long" });
}

function formatDateTime(date) {
  return new Date(date).toLocaleString("fr-FR", { dateStyle: "medium", timeStyle: "short" });
}

export default function Profile() {
  const { user, logout } = useAuth();
  const navigate = useNavigate();
  const fileInput = useRef(null);

  const [profile, setProfile] = useState(null);
  const [tab, setTab] = useState("infos");
  const [loading, setLoading] = useState(true);
  const [photoBusy, setPhotoBusy] = useState(false);
  const [error, setError] = useState("");
  const [notice, setNotice] = useState("");

  useEffect(() => {
    api
      .getProfile()
      .then(setProfile)
      .catch((e) => setError(e.message))
      .finally(() => setLoading(false));
  }, []);

  async function handleLogout() {
    await logout();
    navigate("/login", { replace: true });
  }

  // US-22 : téléverser une photo
  async function handlePhoto(e) {
    const file = e.target.files[0];
    e.target.value = "";
    if (!file) return;

    setError("");
    setNotice("");
    if (file.size > 2 * 1024 * 1024) {
      setError("La photo ne doit pas dépasser 2 Mo");
      return;
    }

    setPhotoBusy(true);
    try {
      setProfile(await api.uploadPhoto(file));
      setNotice("Photo de profil mise à jour.");
    } catch (err) {
      setError(err.message);
    } finally {
      setPhotoBusy(false);
    }
  }

  // US-22 : supprimer la photo
  async function handleRemovePhoto() {
    setPhotoBusy(true);
    setError("");
    setNotice("");
    try {
      setProfile(await api.removePhoto());
      setNotice("Photo supprimée.");
    } catch (err) {
      setError(err.message);
    } finally {
      setPhotoBusy(false);
    }
  }

  return (
    <div className="dashboard">
      <header className="topbar">
        <Link to="/dashboard" className="logo small" style={{ textDecoration: "none" }}>
          iSport
        </Link>
        <div className="topbar-right">
           <NotificationBell />
          <UserPill login={user.login} />
          <button className="secondary" onClick={handleLogout}>
            Se déconnecter
          </button>
        </div>
      </header>

      <main className="content">
        <Link to="/dashboard" className="btn-link">
          ← Retour aux événements
        </Link>

        <h2 className="section-title">Mon profil</h2>

        {loading && <p className="muted">Chargement...</p>}
        {notice && <div className="alert success profile-wide">{notice}</div>}
        {error && <div className="alert error profile-wide">{error}</div>}

        {profile && (
          <>
            <div className="profile-card">
              <div className="profile-head">
                {profile.photoUrl ? (
                  <img className="profile-avatar" src={profile.photoUrl} alt="Photo de profil" />
                ) : (
                  <div className="profile-avatar">{profile.login.slice(0, 2).toUpperCase()}</div>
                )}
                <div>
                  <h3>{profile.login}</h3>
                  <p className="muted">
                    {ROLES[profile.role] || profile.role} · Membre depuis {formatDate(profile.createdAt)}
                  </p>
                  <div className="profile-photo-actions">
                    <input
                      ref={fileInput}
                      type="file"
                      accept="image/jpeg,image/png,image/webp"
                      onChange={handlePhoto}
                      hidden
                    />
                    <button
                      type="button"
                      className="btn-small"
                      disabled={photoBusy}
                      onClick={() => fileInput.current.click()}
                    >
                      {profile.photoUrl ? "Changer la photo" : "Ajouter une photo"}
                    </button>
                    {profile.photoUrl && (
                      <button
                        type="button"
                        className="btn-small danger-outline"
                        disabled={photoBusy}
                        onClick={handleRemovePhoto}
                      >
                        Supprimer
                      </button>
                    )}
                  </div>
                </div>
              </div>
            </div>

            <div className="profile-tabs">
              {TABS.map((t) => (
                <button
                  key={t.id}
                  type="button"
                  className={tab === t.id ? "active" : ""}
                  onClick={() => setTab(t.id)}
                >
                  {t.label}
                </button>
              ))}
            </div>

            {tab === "infos" && <InfosForm profile={profile} onSaved={setProfile} />}
            {tab === "securite" && <PasswordForm />}
            {tab === "stats" && <Stats />}
            {tab === "historique" && <History />}
          </>
        )}
      </main>
    </div>
  );
}

// US-19 : modifier login et e-mail
function InfosForm({ profile, onSaved }) {
  const { updateSession } = useAuth();
  const [login, setLogin] = useState(profile.login);
  const [email, setEmail] = useState(profile.email);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [errors, setErrors] = useState({});
  const [notice, setNotice] = useState("");

  async function handleSubmit(e) {
    e.preventDefault();
    setBusy(true);
    setError("");
    setErrors({});
    setNotice("");
    try {
      const data = await api.updateProfile({ login, email });
      updateSession(data); // nouveau jeton (l'e-mail peut avoir changé)
      onSaved(await api.getProfile());
      setNotice("Profil mis à jour.");
    } catch (err) {
      setError(err.message);
      setErrors(err.errors || {});
    } finally {
      setBusy(false);
    }
  }

  return (
    <form className="profile-card profile-form" onSubmit={handleSubmit} noValidate>
      <h3>Modifier mes informations</h3>
      {notice && <div className="alert success">{notice}</div>}
      {error && <div className="alert error">{error}</div>}

      <label>Login</label>
      <input value={login} onChange={(e) => setLogin(e.target.value)} autoComplete="username" />
      {errors.login && <small className="field-error">{errors.login}</small>}

      <label>E-mail</label>
      <input type="email" value={email} onChange={(e) => setEmail(e.target.value)} autoComplete="email" />
      {errors.email && <small className="field-error">{errors.email}</small>}

      <button type="submit" disabled={busy}>
        {busy ? "Enregistrement..." : "Enregistrer"}
      </button>
    </form>
  );
}

// US-19 : changer le mot de passe
function PasswordForm() {
  const empty = { currentPassword: "", newPassword: "", confirmPassword: "" };
  const [form, setForm] = useState(empty);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [errors, setErrors] = useState({});
  const [notice, setNotice] = useState("");

  function handleChange(e) {
    setForm({ ...form, [e.target.name]: e.target.value });
  }

  async function handleSubmit(e) {
    e.preventDefault();
    setBusy(true);
    setError("");
    setErrors({});
    setNotice("");
    try {
      await api.changePassword(form);
      setForm(empty);
      setNotice("Mot de passe modifié.");
    } catch (err) {
      setError(err.message);
      setErrors(err.errors || {});
    } finally {
      setBusy(false);
    }
  }

  return (
    <form className="profile-card profile-form" onSubmit={handleSubmit} noValidate>
      <h3>Changer mon mot de passe</h3>
      {notice && <div className="alert success">{notice}</div>}
      {error && <div className="alert error">{error}</div>}

      <label>Mot de passe actuel</label>
      <input
        name="currentPassword"
        type="password"
        value={form.currentPassword}
        onChange={handleChange}
        autoComplete="current-password"
      />
      {errors.currentPassword && <small className="field-error">{errors.currentPassword}</small>}

      <label>Nouveau mot de passe</label>
      <input
        name="newPassword"
        type="password"
        value={form.newPassword}
        onChange={handleChange}
        autoComplete="new-password"
      />
      {errors.newPassword && <small className="field-error">{errors.newPassword}</small>}

      <label>Confirmation du nouveau mot de passe</label>
      <input
        name="confirmPassword"
        type="password"
        value={form.confirmPassword}
        onChange={handleChange}
        autoComplete="new-password"
      />
      {errors.confirmPassword && <small className="field-error">{errors.confirmPassword}</small>}

      <button type="submit" disabled={busy}>
        {busy ? "Enregistrement..." : "Changer le mot de passe"}
      </button>
    </form>
  );
}

// US-21 : statistiques
function Stats() {
  const [stats, setStats] = useState(null);
  const [error, setError] = useState("");

  useEffect(() => {
    api
      .getProfileStats()
      .then(setStats)
      .catch((e) => setError(e.message));
  }, []);

  if (error) return <div className="alert error profile-wide">{error}</div>;
  if (!stats) return <p className="muted">Chargement...</p>;

  const cards = [
    ["Événements créés", stats.eventsCreated],
    ["Événements rejoints", stats.eventsJoined],
    ["À venir", stats.upcomingEvents],
    ["Passés", stats.pastEvents],
    ["Messages envoyés", stats.messagesSent],
  ];

  return (
    <div className="stats-grid">
      {cards.map(([label, value]) => (
        <div key={label} className="stat-card">
          <strong>{value}</strong>
          <span>{label}</span>
        </div>
      ))}
    </div>
  );
}

// US-20 : historique des événements passés et futurs
function History() {
  const [items, setItems] = useState(null);
  const [error, setError] = useState("");

  useEffect(() => {
    api
      .getProfileHistory()
      .then(setItems)
      .catch((e) => setError(e.message));
  }, []);

  if (error) return <div className="alert error profile-wide">{error}</div>;
  if (!items) return <p className="muted">Chargement...</p>;

  const now = new Date();
  const upcoming = items
    .filter((i) => new Date(i.dateHeure) >= now)
    .sort((a, b) => new Date(a.dateHeure) - new Date(b.dateHeure));
  const past = items
    .filter((i) => new Date(i.dateHeure) < now)
    .sort((a, b) => new Date(b.dateHeure) - new Date(a.dateHeure));

  return (
    <div className="history">
      <HistoryList title="À venir" items={upcoming} empty="Aucun événement à venir." />
      <HistoryList title="Passés" items={past} empty="Aucun événement passé." />
    </div>
  );
}

function HistoryList({ title, items, empty }) {
  return (
    <section>
      <h3>
        {title} ({items.length})
      </h3>
      {items.length === 0 ? (
        <p className="muted">{empty}</p>
      ) : (
        items.map((i) => (
          <Link key={`${i.role}-${i.eventId}`} to={`/events/${i.eventId}`} className="history-item">
            <div>
              <strong>{i.titre}</strong>
              <p className="muted">
                {i.sport} · {i.lieu} · {formatDateTime(i.dateHeure)}
              </p>
            </div>
            <div className="history-badges">
              <span className="badge">{ROLES_EVENT[i.role]}</span>
              {i.statut !== "OUVERT" && (
                <span className={`badge ${i.statut.toLowerCase()}`}>{STATUTS[i.statut]}</span>
              )}
            </div>
          </Link>
        ))
      )}
    </section>
  );
}