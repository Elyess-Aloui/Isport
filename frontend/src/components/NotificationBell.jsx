import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { api } from "../api.js";

// US-17 : cloche avec le nombre de notifications non lues (rafraîchi toutes les 30 secondes)
export default function NotificationBell() {
  const [count, setCount] = useState(0);

  useEffect(() => {
    let active = true;

    function load() {
      api
        .getUnreadCount()
        .then((data) => active && setCount(data.count))
        .catch(() => {});
    }

    load();
    const timer = setInterval(load, 30000);
    window.addEventListener("notifications-changed", load); // la page Notifications nous prévient
    return () => {
      active = false;
      clearInterval(timer);
      window.removeEventListener("notifications-changed", load);
    };
  }, []);

  return (
    <Link
      to="/notifications"
      className="bell"
      title="Notifications"
      aria-label={`Notifications, ${count} non lue(s)`}
    >
      <svg
        width="20"
        height="20"
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth="2"
        strokeLinecap="round"
        strokeLinejoin="round"
        aria-hidden="true"
      >
        <path d="M18 8a6 6 0 0 0-12 0c0 7-3 9-3 9h18s-3-2-3-9" />
        <path d="M13.7 21a2 2 0 0 1-3.4 0" />
      </svg>
      {count > 0 && <span className="bell-badge">{count > 99 ? "99+" : count}</span>}
    </Link>
  );
}