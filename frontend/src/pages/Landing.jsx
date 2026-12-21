import { useEffect, useState } from "react";
import { Link, Navigate } from "react-router-dom";
import { useAuth } from "../AuthContext.jsx";
import "../landing.css";

const PART1 = "Organise et rejoins des matchs ";
const PART2 = "près de chez toi";
const FULL_LENGTH = PART1.length + PART2.length;

// Page d'accueil publique : c'est la premiere page affichee sur "/"
// Un utilisateur deja connecte est renvoye directement vers son tableau de bord
export default function Landing() {
  const { user, loading } = useAuth();
  const [typed, setTyped] = useState(0); // nombre de lettres deja ecrites

  // Animation "machine a ecrire" du titre
  useEffect(() => {
    const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    if (reduceMotion) {
      setTyped(FULL_LENGTH);
      return;
    }
    let timer;
    const start = setTimeout(() => {
      timer = setInterval(() => {
        setTyped((n) => {
          if (n >= FULL_LENGTH) {
            clearInterval(timer);
            return n;
          }
          return n + 1;
        });
      }, 55); // vitesse : 55 ms par lettre (change ce nombre pour aller plus vite/lentement)
    }, 400);
    return () => {
      clearTimeout(start);
      clearInterval(timer);
    };
  }, []);

  if (!loading && user) return <Navigate to="/dashboard" replace />;

  const n1 = Math.min(typed, PART1.length);
  const n2 = Math.max(0, typed - PART1.length);

  return (
    <div className="lp">
      <header className="lp-nav">
        <Link to="/" className="lp-logo">iSport</Link>
        <nav className="lp-actions" aria-label="Compte">
          <Link to="/login" className="lp-link">Connexion</Link>
          <Link to="/register" className="lp-btn">S'inscrire</Link>
        </nav>
      </header>

      <main className="lp-hero">
        <p className="lp-badge">
          <span aria-hidden="true">🏆</span> Le sport entre particuliers
        </p>

        <h1 aria-label={PART1 + PART2}>
          <span aria-hidden="true">
            {PART1.slice(0, n1)}
            {n2 === 0 && typed < FULL_LENGTH && <i className="lp-caret" />}
            <span className="lp-hidden">{PART1.slice(n1)}</span>
            <span className="lp-accent">{PART2.slice(0, n2)}</span>
            {n2 > 0 && typed < FULL_LENGTH && <i className="lp-caret" />}
            <span className="lp-hidden">{PART2.slice(n2)}</span>
          </span>
        </h1>

        <p className="lp-sub">
          Football, tennis, basket... trouve ton match et joue avec des joueurs de ta région.
        </p>
      </main>
    </div>
  );
}