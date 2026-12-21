          //formulaire de création et modification
import { useState } from "react";
// Limites de joueurs par sport
const SPORT_LIMITS = {
  football: { min: 2, max: 11 },
  basket: { min: 2, max: 10 },
  basketball: { min: 2, max: 10 },
  tennis: { min: 2, max: 4 },
  volley: { min: 2, max: 12 },
  volleyball: { min: 2, max: 12 },
  handball: { min: 2, max: 14 },
  padel: { min: 2, max: 4 },
};
const getLimits = (sport) =>
  SPORT_LIMITS[(sport || "").trim().toLowerCase()] || { min: 2, max: 100 };
// Formulaire partage par la creation (US-05) et la modification (US-06)
export default function EventForm({ initial, submitLabel, onSubmit }) {
  const [form, setForm] = useState(
    initial || { titre: "", sport: "", description: "", date: "", heure: "", lieu: "", maxParticipants: 10 }
  );
  const [errors, setErrors] = useState({});
  const [serverError, setServerError] = useState("");
  const [submitting, setSubmitting] = useState(false);

  const handleChange = (e) => setForm({ ...form, [e.target.name]: e.target.value });

  function validate() {
    const e = {};
    if (!form.titre.trim()) e.titre = "Le titre est obligatoire";
    if (!form.sport.trim()) e.sport = "Le sport est obligatoire";
    if (!form.lieu.trim()) e.lieu = "Le lieu est obligatoire";
    if (!form.date || !form.heure) e.dateHeure = "La date et l'heure sont obligatoires";
    else if (new Date(`${form.date}T${form.heure}`) <= new Date()) e.dateHeure = "La date doit être dans le futur";
      const max = Number(form.maxParticipants);
    const limits = getLimits(form.sport);
    if (!Number.isInteger(max) || max < limits.min || max > limits.max)
      e.maxParticipants = `Pour ${form.sport || "ce sport"}, le nombre de joueurs doit être entre ${limits.min} et ${limits.max}`;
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
      await onSubmit({
        titre: form.titre,
        sport: form.sport,
        description: form.description,
        dateHeure: `${form.date}T${form.heure}:00`,
        lieu: form.lieu,
        maxParticipants: Number(form.maxParticipants),
      });
    } catch (err) {
      setErrors(err.errors || {});
      setServerError(err.message);
    } finally {
      setSubmitting(false);
    }
  }

  const field = (name) => errors[name] && <small className="field-error">{errors[name]}</small>;

  return (
    <form className="card wide" onSubmit={handleSubmit} noValidate>
      {serverError && <div className="alert error">{serverError}</div>}

      <label>Titre</label>
      <input name="titre" value={form.titre} onChange={handleChange} />
      {field("titre")}

      <label>Sport</label>
      <input name="sport" value={form.sport} onChange={handleChange} placeholder="Football, basket, tennis..." />
      {field("sport")}

      <label>Description (facultatif)</label>
      <textarea name="description" value={form.description} onChange={handleChange} rows={3} />
      {field("description")}

      <div className="row">
        <div>
          <label>Date</label>
          <input name="date" type="date" value={form.date} onChange={handleChange} />
        </div>
        <div>
          <label>Heure</label>
          <input name="heure" type="time" value={form.heure} onChange={handleChange} />
        </div>
      </div>
      {field("dateHeure")}

      <label>Lieu</label>
      <input name="lieu" value={form.lieu} onChange={handleChange} />
      {field("lieu")}

      <label>Nombre maximum de participants</label>
            <input
        name="maxParticipants"
        type="number"
        min={getLimits(form.sport).min}
        max={getLimits(form.sport).max}
        value={form.maxParticipants}
        onChange={handleChange}
      />
      <small>Limite pour {form.sport || "ce sport"} : {getLimits(form.sport).min} à {getLimits(form.sport).max} joueurs</small>
      {field("maxParticipants")}

      <button type="submit" disabled={submitting}>
        {submitting ? "Enregistrement..." : submitLabel}
      </button>
    </form>
  );
}
