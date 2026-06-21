#!/usr/bin/env bash
# 3.er hard-stop del harness: detección de no-progreso MECÁNICA. No depende de que
# el agente anote honestamente sus fallos en progress (eso es el no-progreso BLANDO,
# regla "misma feature falla 2 veces" de .claude/loop.md). Este es el duro: toma una
# firma del estado — hash del árbol git (commits + working tree) + recuento de
# features `pass` — y, llamado entre iteraciones, aborta si N iteraciones
# consecutivas no cambian ni el árbol ni el número de pass.
#
# Uso:
#   scripts/no-progress.sh [N]     Comprueba progreso. N = nº de iteraciones
#                                  estancadas consecutivas antes de abortar (default 2;
#                                  override con env NO_PROGRESS_LIMIT).
#   scripts/no-progress.sh reset   Limpia el estado. Llamar al inicio de cada run.
#
# Estado en .loop-state/: no-progress-sig (última firma), no-progress-count
# (estancamientos consecutivos).
# Exit 0 = hay progreso (o aún no hay historia suficiente: línea base).
# Exit 3 = estancado N veces consecutivas → el caller debe abortar el loop.
# Exit 2 = uso incorrecto.
set -euo pipefail

cd "$(dirname "$0")/.."
STATE_DIR=.loop-state
SIG_FILE="$STATE_DIR/no-progress-sig"
COUNT_FILE="$STATE_DIR/no-progress-count"
mkdir -p "$STATE_DIR"

if [ "${1:-}" = "reset" ]; then
  rm -f "$SIG_FILE" "$COUNT_FILE"
  echo "no-progress: estado reseteado"
  exit 0
fi

LIMIT="${1:-${NO_PROGRESS_LIMIT:-2}}"
case "$LIMIT" in
  ''|*[!0-9]*) echo "no-progress: N debe ser un entero, recibido '$LIMIT'" >&2; exit 2 ;;
esac
[ "$LIMIT" -ge 1 ] || { echo "no-progress: N debe ser >= 1" >&2; exit 2; }

# Firma del estado: árbol commiteado + cambios sin commitear + nº de features pass.
tree=$(git rev-parse 'HEAD^{tree}' 2>/dev/null || echo no-head)
dirty=$(git status --porcelain 2>/dev/null | git hash-object --stdin 2>/dev/null || echo no-git)
if [ -f feature-list.json ]; then
  pass=$(jq -r '[.features[] | select(.status == "pass")] | length' feature-list.json 2>/dev/null || echo NA)
else
  pass=NA
fi
sig="tree=$tree|dirty=$dirty|pass=$pass"

prev_sig=""
[ -f "$SIG_FILE" ] && prev_sig=$(cat "$SIG_FILE")
prev_count=0
[ -f "$COUNT_FILE" ] && prev_count=$(tr -d '[:space:]' < "$COUNT_FILE")
case "$prev_count" in ''|*[!0-9]*) prev_count=0 ;; esac

if [ -z "$prev_sig" ]; then
  # Primera observación del run: fija la línea base, sin veredicto todavía.
  printf '%s' "$sig" > "$SIG_FILE"
  echo 0 > "$COUNT_FILE"
  echo "no-progress: línea base fijada (pass=$pass)"
  exit 0
fi

if [ "$sig" = "$prev_sig" ]; then
  count=$((prev_count + 1))
  echo "$count" > "$COUNT_FILE"   # misma firma: no reescribimos SIG_FILE
  if [ "$count" -ge "$LIMIT" ]; then
    echo "no-progress: ESTANCADO — $count iteraciones consecutivas sin cambios (límite $LIMIT). Abortar el loop." >&2
    exit 3
  fi
  echo "no-progress: sin cambios ($count/$LIMIT estancadas; pass=$pass)"
  exit 0
fi

# Hubo cambios: nueva línea base, contador a cero.
printf '%s' "$sig" > "$SIG_FILE"
echo 0 > "$COUNT_FILE"
echo "no-progress: progreso detectado (pass=$pass)"
exit 0
