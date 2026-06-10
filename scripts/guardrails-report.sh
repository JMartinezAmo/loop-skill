#!/usr/bin/env bash
# Resumen post-run del loop, en markdown (apto para pegar en claude-progress.md):
# - iteraciones consumidas vs budget
# - commits del run (mensajes loop(F##): …)
# - estado de las features (pass/pending/fail)
# - ventana temporal del run (primer→último commit loop)
set -euo pipefail

cd "$(dirname "$0")/.."
MAX_ITERATIONS=10

echo "## Guardrails report — $(date '+%Y-%m-%d %H:%M')"
echo

if [ -f .loop-state/iteration ]; then
  iter=$(tr -d '[:space:]' < .loop-state/iteration)
else
  iter=0
fi
echo "- Iteraciones consumidas: ${iter}/${MAX_ITERATIONS}"

pass=$(jq -r '[.features[] | select(.status == "pass")] | length' feature-list.json)
pending=$(jq -r '[.features[] | select(.status == "pending")] | length' feature-list.json)
failed=$(jq -r '[.features[] | select(.status == "fail")] | length' feature-list.json)
total=$(jq -r '.features | length' feature-list.json)
echo "- Features: ${pass} pass / ${pending} pending / ${failed} fail (de ${total})"

loop_commits=$(git log --oneline --grep='^loop(' | wc -l | tr -d ' ')
echo "- Commits del run: ${loop_commits}"

if [ "$loop_commits" -gt 0 ]; then
  # tail consume todo el pipe (sin SIGPIPE); para el último commit, -1 evita el pipe
  first_ts=$(git log --grep='^loop(' --format='%ci' | tail -1)
  last_ts=$(git log --grep='^loop(' -1 --format='%ci')
  echo "- Ventana del run: ${first_ts} → ${last_ts}"
  echo
  echo "### Commits"
  echo
  echo '```'
  git log --oneline --grep='^loop('
  echo '```'
fi

echo
echo "### Features por estado"
echo
jq -r '.features[] | "- \(.id) [\(.status)] \(.title)"' feature-list.json

echo
if [ "$pending" -eq 0 ] && [ "$failed" -eq 0 ]; then
  echo "**Goal COMPLETO.**"
elif [ "$failed" -gt 0 ]; then
  echo "**Hay features en fail — requiere revisión humana.**"
else
  echo "**Goal incompleto (${pending} pending) — resetear contador y lanzar otro run si procede.**"
fi
