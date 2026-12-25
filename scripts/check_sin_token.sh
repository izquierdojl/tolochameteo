#!/usr/bin/env bash
set -euo pipefail

# Falla si una compilación publicada vuelve a incorporar el token familiar.
# Uso: scripts/check_sin_token.sh [raiz]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RAIZ="${1:-$(dirname "$SCRIPT_DIR")}"

for ruta in "$RAIZ/.github/workflows" "$RAIZ/Dockerfile"; do
  if [[ ! -e "$ruta" ]]; then
    echo "✗ check_sin_token: no existe $ruta" >&2
    exit 1
  fi
done

if grep -rn 'PROXY_TOKEN' "$RAIZ/.github/workflows" "$RAIZ/Dockerfile" >&2; then
  echo "✗ check_sin_token: las releases son públicas y no pueden llevar el token familiar." >&2
  exit 1
fi

echo "check_sin_token: ninguna compilación publicada incluye el token"
