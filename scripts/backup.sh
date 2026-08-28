#!/usr/bin/env bash
set -euo pipefail

compose_file="${COMPOSE_FILE:-compose.yaml}"
backup_root="${BACKUP_DIR:-backups}"
timestamp="$(date -u +%Y%m%dT%H%M%SZ)"
target="${backup_root}/${timestamp}"

if ! command -v docker >/dev/null 2>&1; then
  echo "Erreur: docker est requis." >&2
  exit 1
fi

umask 077
mkdir -p "${target}"

docker compose -f "${compose_file}" exec -T postgres sh -c \
  'pg_dump --clean --if-exists --no-owner --no-privileges -U "$POSTGRES_USER" "$POSTGRES_DB"' \
  | gzip -9 > "${target}/postgres.sql.gz"

docker compose -f "${compose_file}" exec -T n8n sh -c \
  'tar -C /home/node -czf - .n8n' \
  > "${target}/n8n-data.tar.gz"

if command -v sha256sum >/dev/null 2>&1; then
  (
    cd "${target}"
    sha256sum postgres.sql.gz n8n-data.tar.gz > SHA256SUMS
  )
fi

printf 'Sauvegarde creee: %s\n' "${target}"
printf '%s\n' "Conserver N8N_ENCRYPTION_KEY separement: elle n'est jamais copiee ici."

