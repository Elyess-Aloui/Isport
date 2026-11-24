import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

// Frontend sur http://localhost:3000 ; les appels /api sont envoyes au backend Spring Boot (8080)
export default defineConfig({
  plugins: [react()],
  server: {
    port: 3000,
    proxy: {
      "/api": "http://localhost:8080",
    },
  },
});