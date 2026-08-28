#!/usr/bin/env bash
set -euo pipefail

if ! command -v openssl >/dev/null 2>&1; then
  echo "Erreur: openssl est requis." >&2
  exit 1
fi

umask 077

printf '%s\n' "# Copier ces lignes dans Coolify ou dans un fichier .env prive."
printf 'POSTGRES_PASSWORD=%s\n' "$(openssl rand -hex 32)"
printf 'N8N_ENCRYPTION_KEY=%s\n' "$(openssl rand -hex 32)"
printf 'N8N_RUNNERS_AUTH_TOKEN=%s\n' "$(openssl rand -hex 32)"

