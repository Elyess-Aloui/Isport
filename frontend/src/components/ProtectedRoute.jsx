import { Navigate } from "react-router-dom";
import { useAuth } from "../AuthContext.jsx";

// Les pages protegees ne sont accessibles qu'a un utilisateur connecte
export default function ProtectedRoute({ children }) {
  const { user, loading } = useAuth();
  if (loading) return <p className="center-text">Chargement...</p>;
  if (!user) return <Navigate to="/login" replace />;
  return children;
}