import { useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { api } from "../api.js";

const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

// US-01 : inscription | US-02 : validation des champs
export default function Register() {
  const navigate = useNavigate();
  const [form, setForm] = useState({ login: "", email: "", password: "", confirmPassword: "" });
  const [errors, setErrors] = useState({});
  const [serverError, setServerError] = useState("");
  const [submitting, setSubmitting] = useState(false);

  const handleChange = (e) => setForm({ ...form, [e.target.name]: e.target.value });

  function validate() {
    const e = {};
    if (form.login.trim().length < 3) e.login = "Le login doit contenir au moins 3 caractères";
    if (!EMAIL_REGEX.test(form.email)) e.email = "L'email n'est pas valide";
    if (form.password.length < 8) e.password = "Le mot de passe doit contenir au moins 8 caractères";
    if (form.confirmPassword !== form.password) e.confirmPassword = "Les mots de passe ne correspondent pas";
    return e;
  }

  async function handleSubmit(e) {
    e.preventDefault();
    setServerError("");
    const found = validate();
    setErrors(found);
    if (Object.keys(found).length > 0) return;

    setSubmitting(true);
    try {
      await api.register(form);
      navigate("/login", { state: { registered: true } });
    } catch (err) {
      setErrors(err.errors || {});
      setServerError(err.message);
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <div className="auth-page">
      <form className="card" onSubmit={handleSubmit} noValidate>
        <h1 className="logo">iSport</h1>
        <p className="subtitle">Créer un compte</p>

        {serverError && <div className="alert error">{serverError}</div>}

        <label>Login</label>
        <input name="login" value={form.login} onChange={handleChange} autoComplete="username" />
        {errors.login && <small className="field-error">{errors.login}</small>}

        <label>Email</label>
        <input name="email" type="email" value={form.email} onChange={handleChange} autoComplete="email" />
        {errors.email && <small className="field-error">{errors.email}</small>}

        <label>Mot de passe</label>
        <input name="password" type="password" value={form.password} onChange={handleChange} autoComplete="new-password" />
        {errors.password && <small className="field-error">{errors.password}</small>}

        <label>Confirmation du mot de passe</label>
        <input name="confirmPassword" type="password" value={form.confirmPassword} onChange={handleChange} autoComplete="new-password" />
        {errors.confirmPassword && <small className="field-error">{errors.confirmPassword}</small>}

        <button type="submit" disabled={submitting}>
          {submitting ? "Inscription..." : "S'inscrire"}
        </button>

        <p className="switch">
          Déjà un compte ? <Link to="/login">Se connecter</Link>
        </p>
      </form>
    </div>
  );
}