# AegirxCare Hub — Commandes rapides

Point d'entrée unique pour piloter les **7 microservices Spring Boot**, le **frontend Angular**, la **gateway Nginx** et la **génération OpenAPI → TypeScript**.

## Commandes (`./hub.sh` dans Git Bash ou `.\hub.ps1` dans PowerShell)

Depuis `aegirxCare-hub/` :

| Commande (Git Bash / Linux / macOS) | Commande (PowerShell) | Action |
| :--- | :--- | :--- |
| `./hub.sh up` | `.\hub.ps1 up` | Build et démarre toute la stack Docker (`frontend` + 7 microservices + `gateway` sur `:8080`) |
| `./hub.sh down` | `.\hub.ps1 down` | Arrête et supprime les conteneurs |
| `./hub.sh restart` | `.\hub.ps1 restart` | Rebuild et redémarre toute la stack |
| `./hub.sh status` | `.\hub.ps1 status` | Affiche l'état des conteneurs et teste `/api/<service>/health` sur les 7 services |
| `./hub.sh logs [service]` | `.\hub.ps1 logs [service]` | Suit les logs en direct (ex. `./hub.sh logs service-gmao`) |
| `./hub.sh sync-api` | `.\hub.ps1 sync-api` | **Télécharge les 7 `/v3/api-docs` depuis Spring Boot**, met à jour les `openapi.json` et régénère les services Angular TypeScript |
| `./hub.sh gen-ts` | `.\hub.ps1 gen-ts` | Régénère les services Angular TypeScript depuis les `openapi.json` locaux sans lancer Docker |
| `./hub.sh test-all` | `.\hub.ps1 test-all` | Exécute les tests Maven des 7 microservices + les tests Vitest d'Angular |

## URLs utiles (quand `.\hub.ps1 up` tourne)

- **Application Angular :** `http://localhost:8080`
- **Swagger UI par microservice :**
  - `http://localhost:8080/api/achats/swagger-ui.html`
  - `http://localhost:8080/api/finances/swagger-ui.html`
  - `http://localhost:8080/api/gmao/swagger-ui.html`
  - `http://localhost:8080/api/logistique/swagger-ui.html`
  - `http://localhost:8080/api/pui/swagger-ui.html`
  - `http://localhost:8080/api/qualite/swagger-ui.html`
  - `http://localhost:8080/api/rh/swagger-ui.html`
- **OpenAPI JSON brut :** `http://localhost:8080/api/<service>/v3/api-docs`

## Workflow type après ajout d'une route Java

1. Ajoute ton endpoint dans un `@RestController` (ex. `GmaoController.java`).
2. Lance `.\hub.ps1 up` (ou `docker compose up --build -d service-gmao`).
3. Lance `.\hub.ps1 sync-api` → `openapi.json` + `aegirxCare/src/app/core/api/*.api.service.ts` sont mis à jour automatiquement.
