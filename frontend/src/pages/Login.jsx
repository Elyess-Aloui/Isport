import { useState } from "react";
import { Link, useLocation, useNavigate } from "react-router-dom";
import { useAuth } from "../AuthContext.jsx";

// US-03 : connexion avec email + mot de passe
export default function Login() {
  const { login } = useAuth();
  const navigate = useNavigate();
  const location = useLocation();
  const [form, setForm] = useState({ email: "", password: "" });
  const [error, setError] = useState("");
  const [submitting, setSubmitting] = useState(false);

  const handleChange = (e) => setForm({ ...form, [e.target.name]: e.target.value });

  async function handleSubmit(e) {
    e.preventDefault();
    setError("");
    if (!form.email || !form.password) {
      setError("Veuillez remplir l'email et le mot de passe");
      return;
    }
    setSubmitting(true);
    try {
      await login(form.email, form.password);
      navigate("/dashboard", { replace: true });
    } catch (err) {
      setError(err.message);
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <div className="auth-page">
      <form className="card" onSubmit={handleSubmit} noValidate>
        <h1 className="logo">iSport</h1>
        <p className="subtitle">Connexion</p>

        {location.state?.registered && (
          <div className="alert success">Compte créé avec succès. Vous pouvez vous connecter.</div>
        )}
        {error && <div className="alert error">{error}</div>}

        <label>Email</label>
        <input name="email" type="email" value={form.email} onChange={handleChange} autoComplete="email" />

        <label>Mot de passe</label>
        <input name="password" type="password" value={form.password} onChange={handleChange} autoComplete="current-password" />

        <div className="forgot-link">
          <Link to="/reset-password">Mot de passe oublié ?</Link>
        </div>

        <button type="submit" disabled={submitting}>
          {submitting ? "Connexion..." : "Se connecter"}
        </button>

        <p className="switch">
          Pas encore de compte ? <Link to="/register">S'inscrire</Link>
        </p>
      </form>
    </div>
  );
}