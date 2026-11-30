#!/bin/sh
set -eu

case "${CONFIGURATION:-}" in
  Release*|Profile*) ;;
  *) exit 0 ;;
esac

client_env="$(dirname "$0")/../.env"
if [ ! -f "$client_env" ]; then
  echo "error: Provide the Flutter client .env before building for distribution." >&2
  exit 1
fi

if LC_ALL=C grep -Eiq '^[[:space:]]*(export[[:space:]]+)?OPEN_?AI_([A-Z_]+)[[:space:]]*=|sk-(proj-|svcacct-|admin-)?[A-Za-z0-9_-]{24,}' "$client_env"; then
  echo "error: Remove OpenAI settings and server keys from the bundled client .env." >&2
  exit 1
fi
