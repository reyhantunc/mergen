#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
usage() {
  cat <<'USAGE'
Mergen local launcher (Linux, macOS or WSL2)
Usage: ./run.sh [up|down|status|logs|--help]
  up      Build Flutter and start an isolated local Docker Compose stack.
  down    Stop the stack; keep its database volume.
  status  Show this stack's service state.
  logs    Follow this stack's logs (Ctrl+C exits).
The default command is up. See README.md for prerequisites and limitations.
USAGE
}
command="${1:-up}"
case "$command" in
  -h|--help|help) usage; exit 0 ;;
  up|down|status|logs) ;;
  *) usage >&2; exit 2 ;;
esac
if [[ $# -gt 1 ]]; then usage >&2; exit 2; fi
if [[ "$command" == up ]]; then
  FLUTTER_BIN="${FLUTTER_BIN:-flutter}"
  if ! command -v "$FLUTTER_BIN" >/dev/null 2>&1; then
    echo "Flutter executable not found. Install Flutter or set FLUTTER_BIN." >&2
    exit 1
  fi
fi
command -v docker >/dev/null 2>&1 || { echo "Docker is required." >&2; exit 1; }
docker compose version >/dev/null
if [[ "$command" == up ]]; then
  docker info >/dev/null
  command -v openssl >/dev/null 2>&1 || { echo "OpenSSL is required to generate a local database password." >&2; exit 1; }
  if [[ ! -e "$ROOT/.env" ]]; then
    (umask 077; set -o noclobber; printf 'POSTGRES_PASSWORD=%s\nMERGEN_PORT=8080\n' "$(openssl rand -hex 24)" > "$ROOT/.env")
    echo "Created private local .env (do not commit it)."
  fi
  (cd "$ROOT/frontend"; "$FLUTTER_BIN" pub get; "$FLUTTER_BIN" build web --release --no-web-resources-cdn)
elif [[ ! -f "$ROOT/.env" ]]; then
  echo "No local .env found. Start with ./run.sh up first." >&2
  exit 1
fi
# This project name and loopback-only listener are separate from the live k3s installation.
compose=(docker compose --project-name mergen-local --project-directory "$ROOT" --env-file "$ROOT/.env" -f "$ROOT/compose.yaml")
case "$command" in
  up)
    "${compose[@]}" up --build --detach --wait --wait-timeout 240
    echo "Mergen is ready. Open http://127.0.0.1:<MERGEN_PORT from .env> (default 8080)."
    echo "News collection starts automatically; an empty database may take a few minutes to fill."
    ;;
  down) "${compose[@]}" down ;;
  status) "${compose[@]}" ps --all ;;
  logs) "${compose[@]}" logs --follow --tail 100 ;;
esac
