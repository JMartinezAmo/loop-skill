# Session Progress

## Completed Features
- [x] SEED: estructura del harness creada a mano (sesión de setup, 2026-06-10):
  git init, CLAUDE.md, SPEC.md, feature-list.json (F01-F12 pending),
  .claude/loop.md, .claude/settings.json, scripts/verify.sh,
  scripts/loop-local.sh, PLAN-LOOP.md, docs/claims-verificados.md.
- [x] F02 (iter 1, 2026-06-10): templates/claude-progress.template.md — plantilla
  genérica del patrón Anthropic con placeholders. verify 0, gate completo verde.
- [x] F03 (iter 2, 2026-06-10): templates/feature-list.template.json — mismo schema
  que feature-list.json ($schema_doc + features[]) con 2 ejemplos. verify 0, gate verde.
- [x] F04 (iter 3, 2026-06-10): templates/loop.template.md — loop.md genérico con
  placeholders (MAX_ITER, rutas, stack); 2.5KB < 25KB. verify 0, gate verde.
- [x] F01 (iter 4, 2026-06-10): scripts/preflight.sh — ritual automatizado (pwd,
  progress In Progress/Known Issues vía awk, git log -10, verify.sh tail, siguiente
  pending). Ejecutable, bash 3.2, set -euo pipefail. verify 0, gate verde.
- [x] F05 (iter 5, 2026-06-10): templates/PROMPT.template.md — prompt para ralph
  headless (objetivo 1-feature, contexto mínimo ordenado, prohibiciones, formato
  de salida con verify+commit). verify 0, gate verde.
- [x] F08 (iter 6, 2026-06-10): scripts/setup-dev.sh — detecta bash/jq/git
  (requeridos) y shellcheck/bats (recomendados), imprime `brew install` sin
  ejecutarlo; exit 0 informativo. verify 0, gate verde.
- [x] F06 (iter 7, 2026-06-10): skills/loop-harness/SKILL.md — skill agentskills.io
  (frontmatter name+description) que bootstrapea el harness: templates, checklist
  verificable, gate, 3 modos de ejecución, guardrails no relajables. Copia al
  vault SOLO a mano. verify 0, gate verde.
- [x] F07 (iter 8, 2026-06-10): README.md — estructura, tabla de modos (/loop,
  loop-local, Desktop), prompt de arranque, ciclo de un run, bootstrap en otro
  repo. verify 0, gate verde.
- [x] F10 (iter 9, 2026-06-10): scripts/guardrails-report.sh — resumen post-run
  markdown (iteraciones, commits loop(), ventana temporal, features por estado).
  Bug encontrado y arreglado: SIGPIPE (exit 141) con `git log | head -1` bajo
  pipefail → sustituido por `git log -1`. verify 0, gate verde.

## In Progress
- (nada)

## Not Started
- F09 (bats), F11, F12 (cierre). Ver feature-list.json. Queda 1 iteración de
  budget: la 10 ataca F09; F11+F12 van al run 2 (resetear contador).
  Nota para F09: bats NO está instalado — el verify de F09 debe degradar con
  elegancia (p.ej. validar sintaxis/estructura del .bats) o quedará bloqueada.

## Known Issues
- shellcheck y bats NO están instalados en esta máquina (verificado 2026-06-10).
  verify.sh degrada a `bash -n`. F08 documenta la instalación.

## Architecture Decisions
- Stack bash 3.2-compatible + jq (jq verificado en /usr/bin/jq). Sin frameworks.
- Solo scripts/verify.sh autoriza status=pass: re-ejecuta el comando `verify` de
  cada feature marcada pass (evaluator separado del generator, playbook §7).
- Budget duro: 10 iteraciones por run en `.loop-state/iteration`. verify.sh falla si se supera.
- Expiración de /loop tasks: 7 días según docs oficiales (el playbook decía 3 — corregido,
  ver docs/claims-verificados.md).
- El loop NUNCA escribe en el vault ni en ~/.claude global (deny rules en .claude/settings.json).

## Files Modified (last session)
(seed inicial — ver git log)
