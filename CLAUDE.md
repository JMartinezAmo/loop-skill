# loop-skill — Harness de loops de coding

Repo que construye un harness reutilizable de loops para Claude Code.
Documento de diseño: `AI Agent Loops de Coding en 2026….md` (fuente de verdad).
Spec: `SPEC.md`. Plan del loop activo: `PLAN-LOOP.md`.

## Ritual de arranque (OBLIGATORIO antes de actuar)

1. `pwd` — confirma que estás en este repo.
2. Lee `claude-progress.md`.
3. `git log --oneline -10`.
4. `scripts/verify.sh` — estado base. Si falla, arregla eso primero.
5. Lee `feature-list.json` — identifica la siguiente feature `pending`.

## Convenciones

- Stack: **bash + jq + markdown**. Cero dependencias nuevas sin justificarlo en progress.
- Scripts: `set -euo pipefail`, compatibles con bash 3.2 (macOS), pasan shellcheck
  (si está instalado; si no, mínimo `bash -n`).
- **Una feature por iteración.** Nunca dos a medias.
- Commit por iteración, mensaje: `loop(<feature-id>): <descripción>`.
- `claude-progress.md` se actualiza en cada iteración (qué se hizo, decisiones, bloqueos).
- Solo `scripts/verify.sh` decide si una feature está `pass`. Nada de marcar pass sin
  que su comando `verify` salga 0.

## Guardrails (enforcement en .claude/settings.json y verify.sh)

- Budget: **máx 10 iteraciones por run** (`.loop-state/iteration`). Superado → STOP y reporta.
- PROHIBIDO escribir fuera de este repo. En particular: `~/.claude/` global,
  `~/Projects/claude-code-vault/`. Si una tarea lo pide → STOP y reporta.
- PROHIBIDO: `rm -rf`, `sudo`.
- `git push`: el **loop autónomo nunca lo hace** (en headless la regla `ask` se
  auto-deniega). En sesión interactiva se permite SOLO con petición expresa del
  usuario, vía prompt de permiso (`ask` en `.claude/settings.json`).
- Red: solo docs oficiales (code.claude.com / docs.claude.com).
- Claims del playbook sin verificar en docs oficiales se documentan como
  "pendiente de verificar" en `docs/claims-verificados.md`, nunca como hechos.
