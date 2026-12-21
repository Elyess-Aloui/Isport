import { createContext, useContext, useEffect, useState } from "react";
import { api, clearToken, getToken, setToken } from "./api.js";

const AuthContext = createContext(null);

export function AuthProvider({ children }) {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);

  // Au chargement de la page : si un jeton existe, on verifie qu'il est encore valide
  useEffect(() => {
    if (!getToken()) {
      setLoading(false);
      return;
    }
    api
      .me()
      .then(setUser)
      .catch(() => clearToken())
      .finally(() => setLoading(false));
  }, []);

  // US-03 : connexion
  async function login(email, password) {
    const data = await api.login({ email, password });
    setToken(data.token);
    setUser(data.user);
  }

  // US-04 : deconnexion
  async function logout() {
    try {
      await api.logout();
    } catch {
      /* meme si le serveur ne repond pas, on supprime le jeton local */
    }
    clearToken();
    setUser(null);
  }

  // Apres modification du profil : nouveau jeton + utilisateur a jour
  function updateSession(data) {
    setToken(data.token);
    setUser(data.user);
  }

  return (
    <AuthContext.Provider value={{ user, loading, login, logout, updateSession }}>
      {children}
    </AuthContext.Provider>
  );
}

export const useAuth = () => useContext(AuthContext);