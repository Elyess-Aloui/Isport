# iSport Mobile (Flutter)

Application mobile Flutter connectée au backend Spring Boot (`Isport_events/Isport`).

## Lancer l'application sur un autre PC (membres du groupe)

1. **Démarrer le backend Spring Boot** (sur le port `8080`) :
   ```powershell
   cd Isport_events\Isport
   .\mvnw.cmd spring-boot:run
   ```
   *(Vérifier le mot de passe PostgreSQL dans `src/main/resources/application.properties`.)*

2. **Nettoyer les chemins locaux et installer les dépendances Flutter** :
   ```powershell
   cd isport_mobile
   flutter clean
   flutter pub get
   ```
   *(Indispensable si le dossier a été copié/zippé depuis un autre PC, car `.dart_tool/` et `android/local.properties` contiennent les chemins de l'ancien PC.)*

3. **Lancer l'application** :
   - **Émulateur Android** (se connecte automatiquement à `http://10.0.2.2:8080/api`) :
     ```powershell
     flutter run
     ```
   - **Navigateur (Web)** :
     ```powershell
     flutter run -d web-server --web-port=3001
     ```
     Puis ouvrir `http://localhost:3001`.
   - **Téléphone physique** (sur le même Wi-Fi que le PC qui héberge le backend) :
     ```powershell
     flutter run --dart-define=API_BASE_URL=http://<IP_DU_PC>:8080/api
     ```
