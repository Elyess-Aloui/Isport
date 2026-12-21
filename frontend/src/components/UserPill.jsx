import { Link } from "react-router-dom";

// Pastille du joueur connecté dans la barre du haut : mène vers la page profil
export default function UserPill({ login }) {
  return (
    <Link to="/profile" className="user-pill" title="Mon profil">
      <svg
        width="16"
        height="16"
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth="2"
        strokeLinecap="round"
        strokeLinejoin="round"
        aria-hidden="true"
      >
        <circle cx="12" cy="8" r="4" />
        <path d="M4 20c0-4 4-6 8-6s8 2 8 6" />
      </svg>
      {login}
    </Link>
  );
}