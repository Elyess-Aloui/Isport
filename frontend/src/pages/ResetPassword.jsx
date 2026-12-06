import { useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { api } from "../api";

export default function ResetPassword() {
  const navigate = useNavigate();
  const [step, setStep] = useState("request"); // "request" | "reset"
  const [email, setEmail] = useState("");
  const [token, setToken] = useState("");
  const [newPassword, setNewPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);

  async function handleRequestReset(e) {
    e.preventDefault();
    setError("");
    setMessage("");

    if (!email.trim()) {
      setError("Veuillez saisir votre adresse email.");
      return;
    }

    setLoading(true);
    try {
      await api.forgotPassword({ email });
      setMessage("Si ce compte existe, vous pouvez maintenant définir un nouveau mot de passe.");
      setStep("reset");
    } catch (err) {
      setError(err.message || "Impossible de lancer la récupération.");
    } finally {
      setLoading(false);
    }
  }

  async function handleValidateReset(e) {
    e.preventDefault();
    setError("");
    setMessage("");

    if (newPassword.length < 6) {
      setError("Le nouveau mot de passe doit contenir au moins 6 caractères.");
      return;
    }
    if (newPassword !== confirmPassword) {
      setError("Les deux mots de passe ne correspondent pas.");
      return;
    }

    setLoading(true);
    try {
      await api.resetPassword({
        email,
        token,
        newPassword,
      });
      setMessage("Mot de passe modifié avec succès. Redirection...");
      setTimeout(() => navigate("/login"), 1500);
    } catch (err) {
      setError(err.message || "Erreur lors de la validation du nouveau mot de passe.");
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="auth-page">
      {step === "request" ? (
        <form className="card" onSubmit={handleRequestReset} noValidate>
          <h1 className="logo">iSport</h1>
          <p className="subtitle">Récupération du mot de passe</p>

          {error && <div className="alert error">{error}</div>}
          {message && <div className="alert success">{message}</div>}

          <label>Email du compte</label>
          <input
            type="email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            placeholder="exemple@gmail.com"
            autoComplete="email"
            required
          />

          <button type="submit" disabled={loading}>
            {loading ? "Vérification..." : "Continuer"}
          </button>

          <p className="switch">
            Vous vous souvenez de votre mot de passe ? <Link to="/login">Se connecter</Link>
          </p>
        </form>
      ) : (
        <form className="card" onSubmit={handleValidateReset} noValidate>
          <h1 className="logo">iSport</h1>
          <p className="subtitle">Nouveau mot de passe</p>

          {error && <div className="alert error">{error}</div>}
          {message && <div className="alert success">{message}</div>}

          <label>Code / jeton de vérification</label>
          <input
            type="text"
            value={token}
            onChange={(e) => setToken(e.target.value)}
            placeholder="Code reçu"
            required
          />

          <label>Nouveau mot de passe</label>
          <input
            type="password"
            value={newPassword}
            onChange={(e) => setNewPassword(e.target.value)}
            autoComplete="new-password"
            required
          />

          <label>Confirmer le nouveau mot de passe</label>
          <input
            type="password"
            value={confirmPassword}
            onChange={(e) => setConfirmPassword(e.target.value)}
            autoComplete="new-password"
            required
          />

          <button type="submit" disabled={loading}>
            {loading ? "Validation..." : "Valider la modification"}
          </button>

          <p className="switch">
            <Link to="/login">Retour à la connexion</Link>
          </p>
        </form>
      )}
    </div>
  );
}