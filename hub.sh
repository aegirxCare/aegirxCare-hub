#!/usr/bin/env bash
set -euo pipefail

HUB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$HUB_DIR/.." && pwd)"
FRONTEND_DIR="$ROOT_DIR/aegirxCare"
GATEWAY_URL="http://localhost:8080"
SERVICES=(achats finances gmao logistique pui qualite rh)

show_help() {
  cat <<'EOF'

AegirxCare Hub CLI (Git Bash / Linux / macOS)
---------------------------------------------
  ./hub.sh up               Build et demarre toute la stack (Docker Compose)
  ./hub.sh down             Arrete et supprime les conteneurs
  ./hub.sh restart          Redemarre la stack
  ./hub.sh logs [service]   Affiche les logs en direct (ex: ./hub.sh logs service-gmao)
  ./hub.sh status           Etat Docker + healthcheck des 7 microservices
  ./hub.sh sync-api         Telecharge les 7 OpenAPI live (SpringDoc) + genere les services Angular
  ./hub.sh gen-ts           Regenere les services Angular depuis les openapi.json locaux
  ./hub.sh test-all         Lance tous les tests Maven (7 services) + Angular (Vitest)

EOF
}

ensure_java_home() {
  if [[ -z "${JAVA_HOME:-}" || ! -x "$JAVA_HOME/bin/java" ]]; then
    local candidate
    candidate="$(find "${HOME}/.jdks" -maxdepth 1 -type d -name '*21*' 2>/dev/null | head -n 1 || true)"
    if [[ -n "$candidate" ]]; then
      export JAVA_HOME="$candidate"
      echo "[hub] JAVA_HOME auto-detecte: $JAVA_HOME"
    fi
  fi
}

cmd="${1:-help}"
target="${2:-}"

cd "$HUB_DIR"

case "$cmd" in
  help|-h|--help)
    show_help
    ;;

  up)
    docker compose up --build -d
    ;;

  down)
    docker compose down
    ;;

  restart)
    docker compose down
    docker compose up --build -d
    ;;

  logs)
    if [[ -n "$target" ]]; then
      docker compose logs -f "$target"
    else
      docker compose logs -f
    fi
    ;;

  status)
    docker compose ps
    echo ""
    echo "Healthchecks via gateway ($GATEWAY_URL):"
    for s in "${SERVICES[@]}"; do
      url="$GATEWAY_URL/api/$s/health"
      if body="$(curl -fsS --max-time 3 "$url" 2>/dev/null)"; then
        printf "  [UP]   %-12s -> %s\n" "$s" "$body"
      else
        printf "  [DOWN] %-12s -> %s\n" "$s" "$url"
      fi
    done
    ;;

  sync-api)
    echo "Synchronisation des contrats OpenAPI depuis $GATEWAY_URL..."
    for s in "${SERVICES[@]}"; do
      url="$GATEWAY_URL/api/$s/v3/api-docs"
      out_file="$ROOT_DIR/aegirxCare-$s/openapi.json"
      if body="$(curl -fsS --max-time 5 "$url" 2>/dev/null)"; then
        printf '%s' "$body" | node -e "const d = JSON.parse(require('fs').readFileSync(0,'utf8')); process.stdout.write(JSON.stringify(d, null, 2) + '\n');" > "$out_file"
        echo "  [OK] aegirxCare-$s/openapi.json mis a jour"
      else
        echo "  [WARN] Impossible de joindre $url (conserve le openapi.json local)"
      fi
    done
    echo ""
    (cd "$FRONTEND_DIR" && npm run generate:api)
    ;;

  gen-ts)
    (cd "$FRONTEND_DIR" && npm run generate:api)
    ;;

  test-all)
    ensure_java_home
    for s in "${SERVICES[@]}"; do
      echo ">>> Tests Maven: aegirxCare-$s"
      (cd "$ROOT_DIR/aegirxCare-$s" && ./mvnw test -B -q)
      echo "  [OK] aegirxCare-$s"
    done
    echo ">>> Tests Angular: aegirxCare"
    (cd "$FRONTEND_DIR" && npx ng test --watch=false)
    ;;

  *)
    echo "Commande inconnue: $cmd"
    show_help
    exit 1
    ;;
esac
