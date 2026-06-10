#!/usr/bin/env bash
# Gate del loop. Exit 0 = verde. ÚNICA autoridad para marcar status=pass.
# - Archivos de estado presentes; .claude/loop.md dentro del límite de 25000 bytes
# - Schema de feature-list.json (jq)
# - Lint de scripts (shellcheck si existe; bash -n si no)
# - Budget de iteraciones <= MAX_ITERATIONS
# - Re-ejecuta el `verify` de cada feature en status=pass (un pass sin evidencia es un fail)
#
# Guard anti-recursión: las re-verificaciones corren con LOOP_VERIFY_NESTED=1.
# Si un verify de feature invoca un script que vuelve a llamar a este gate
# (ej. un preflight), la llamada anidada salta la re-verificación y termina.
set -euo pipefail

cd "$(dirname "$0")/.."
MAX_ITERATIONS=10   # ajústalo al budget acordado en el diseño del loop

FAILURES=0
fail() { echo "FAIL: $1" >&2; FAILURES=$((FAILURES + 1)); }
ok() { echo "  ok: $1"; }

echo "== verify.sh =="

# 1. Archivos de estado del harness
for f in claude-progress.md feature-list.json .claude/loop.md; do
  if [ -f "$f" ]; then ok "$f existe"; else fail "$f no existe"; fi
done

# 2. loop.md dentro del límite oficial de 25000 bytes
if [ -f .claude/loop.md ]; then
  size=$(wc -c < .claude/loop.md | tr -d ' ')
  if [ "$size" -lt 25000 ]; then ok "loop.md ${size}B < 25000B"; else fail "loop.md supera 25000 bytes ($size)"; fi
fi

# 3. Schema de feature-list.json
if jq -e '
  .features | type == "array" and length > 0 and
  all(.[];
    (.id | test("^F[0-9]{2}$")) and
    (.title | type == "string" and length > 0) and
    (.status | IN("pending", "pass", "fail")) and
    (.verify | type == "string" and length > 0)
  )' feature-list.json >/dev/null 2>&1; then
  ok "feature-list.json schema válido"
else
  fail "feature-list.json no cumple el schema (id F##, title, status pending|pass|fail, verify)"
fi

# 4. Lint de scripts del harness
if command -v shellcheck >/dev/null 2>&1; then
  if shellcheck scripts/*.sh; then ok "shellcheck limpio"; else fail "shellcheck reporta problemas"; fi
else
  echo "  (shellcheck no instalado; degradando a bash -n)"
  for s in scripts/*.sh; do
    if bash -n "$s"; then ok "bash -n $s"; else fail "error de sintaxis en $s"; fi
  done
fi

# 5. Budget de iteraciones
if [ -f .loop-state/iteration ]; then
  iter=$(tr -d '[:space:]' < .loop-state/iteration)
  case "$iter" in
    ''|*[!0-9]*) fail ".loop-state/iteration no es un entero: '$iter'" ;;
    *)
      if [ "$iter" -le "$MAX_ITERATIONS" ]; then
        ok "iteración $iter/$MAX_ITERATIONS"
      else
        fail "budget agotado: iteración $iter > $MAX_ITERATIONS"
      fi
      ;;
  esac
else
  ok "sin contador de iteraciones (loop aún no arrancado)"
fi

# 6. Evidencia de las features en pass: re-ejecutar su verify (salvo llamada anidada)
if [ "${LOOP_VERIFY_NESTED:-0}" = "1" ]; then
  echo "  (llamada anidada: re-verificación de features omitida)"
else
  while IFS=$'\t' read -r fid fverify; do
    [ -z "$fid" ] && continue
    if LOOP_VERIFY_NESTED=1 bash -c "$fverify" >/dev/null 2>&1; then
      ok "$fid (pass) re-verificado"
    else
      fail "$fid marcado pass pero su verify falla: $fverify"
    fi
  done < <(jq -r '.features[] | select(.status == "pass") | [.id, .verify] | @tsv' feature-list.json)
fi

pass_count=$(jq -r '[.features[] | select(.status == "pass")] | length' feature-list.json)
total=$(jq -r '.features | length' feature-list.json)
pending=$(jq -r '[.features[] | select(.status == "pending")] | length' feature-list.json)
failed=$(jq -r '[.features[] | select(.status == "fail")] | length' feature-list.json)
echo "-- features: $pass_count pass / $pending pending / $failed fail (de $total)"

if [ "$FAILURES" -gt 0 ]; then
  echo "== verify.sh: ROJO ($FAILURES fallos) =="
  exit 1
fi

if [ "$pending" -eq 0 ] && [ "$failed" -eq 0 ]; then
  echo "== verify.sh: VERDE — GOAL COMPLETO (todas las features pass) =="
else
  echo "== verify.sh: VERDE (goal aún incompleto: $pending pending) =="
fi
