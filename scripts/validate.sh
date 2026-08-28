#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${repo_root}"

for command_name in docker python3; do
  if ! command -v "${command_name}" >/dev/null 2>&1; then
    echo "Erreur: ${command_name} est requis pour la validation complete." >&2
    exit 1
  fi
done

export POSTGRES_PASSWORD="${POSTGRES_PASSWORD:-validation-only-postgres-password}"
export N8N_ENCRYPTION_KEY="${N8N_ENCRYPTION_KEY:-validation-only-encryption-key-32-chars}"
export N8N_RUNNERS_AUTH_TOKEN="${N8N_RUNNERS_AUTH_TOKEN:-validation-only-runner-token-32-chars}"
export N8N_HOST="${N8N_HOST:-n8n.example.com}"
export N8N_EDITOR_BASE_URL="${N8N_EDITOR_BASE_URL:-https://n8n.example.com}"
export WEBHOOK_URL="${WEBHOOK_URL:-https://n8n.example.com}"

docker compose -f compose.yaml config --quiet

for workflow in examples/workflows/*.json; do
  python3 -m json.tool "${workflow}" >/dev/null
done

for script in scripts/*.sh; do
  bash -n "${script}"
done

echo "Validation statique reussie. Aucun conteneur n'a ete demarre."

