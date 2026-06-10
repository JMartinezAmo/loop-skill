#!/usr/bin/env bash
# Opción B: loop Ralph acotado, headless. La vía recomendada es /loop en sesión
# interactiva (usa .claude/loop.md); usa esto solo para runs desatendidos cortos.
#
# Uso: scripts/loop-local.sh [max_iteraciones]   (default y tope: 10)
#
# Cada iteración: claude -p con el prompt de .claude/loop.md, log a loop.log,
# commit de seguridad si la iteración dejó cambios sin commitear.
set -euo pipefail

cd "$(dirname "$0")/.."
MAX=${1:-10}
if [ "$MAX" -gt 10 ]; then
  echo "max_iteraciones capado a 10 (guardrail conservador)" >&2
  MAX=10
fi

command -v claude >/dev/null 2>&1 || { echo "claude no está en PATH" >&2; exit 1; }
[ -f .claude/loop.md ] || { echo "falta .claude/loop.md" >&2; exit 1; }

mkdir -p .loop-state
echo "=== loop-local: arranque $(date '+%Y-%m-%d %H:%M:%S') (max $MAX) ===" >> loop.log

for i in $(seq 1 "$MAX"); do
  echo "=== Iteración $i/$MAX — $(date '+%H:%M:%S') ===" | tee -a loop.log

  # Pre-gate: si verify dice goal completo o budget agotado, no lanzar el agente
  if out=$(scripts/verify.sh 2>&1); then
    if echo "$out" | grep -q "GOAL COMPLETO"; then
      echo "Goal completo. Fin del loop." | tee -a loop.log
      break
    fi
  else
    echo "verify.sh en rojo antes de la iteración; el agente intentará arreglarlo." | tee -a loop.log
  fi

  # El prompt de loop.md gestiona el contador y los abort conditions.
  # acceptEdits permite edits de archivos; Bash sigue gateado por settings
  # (deny rules de .claude/settings.json aplican siempre).
  claude -p "$(cat .claude/loop.md)" --permission-mode acceptEdits 2>&1 | tee -a loop.log

  # Commit de seguridad (checkpoint) si el agente dejó cambios sin commitear
  if ! git diff --quiet || ! git diff --cached --quiet; then
    git add -A && git commit -m "loop-local: checkpoint iteración $i" >> loop.log 2>&1 || true
  fi

  sleep 2
done

echo "=== loop-local: fin $(date '+%Y-%m-%d %H:%M:%S') ===" >> loop.log
scripts/verify.sh || true
