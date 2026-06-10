#!/usr/bin/env bash
# Ritual de arranque de CLAUDE.md, automatizado. Salida legible en una pantalla.
# - pwd (confirma repo)
# - resumen de claude-progress.md (In Progress + Known Issues)
# - git log -10
# - scripts/verify.sh (estado base)
# - siguiente feature pending de feature-list.json
set -euo pipefail

cd "$(dirname "$0")/.."

echo "== preflight =="
echo "-- repo: $(pwd)"

echo "-- progress (In Progress / Known Issues):"
awk '/^## (In Progress|Known Issues)/{show=1; print "  " $0; next}
     /^## /{show=0}
     show && NF {print "  " $0}' claude-progress.md

echo "-- git log -10:"
git log --oneline -10 | sed 's/^/  /'

echo "-- verify.sh:"
if scripts/verify.sh | tail -3 | sed 's/^/  /'; then
  :
else
  echo "  (verify.sh ROJO — arreglar esto antes de cualquier feature)"
fi

next=$(jq -r '[.features[] | select(.status == "pending")][0] // empty | "\(.id) — \(.title)"' feature-list.json)
if [ -n "$next" ]; then
  echo "-- siguiente feature pending: $next"
else
  echo "-- sin features pending (goal completo o todo en fail)"
fi
echo "== preflight: fin =="
