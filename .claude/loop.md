# Loop: poner el harness al día — Run 3 (PLAN-LOOP.md)

Eres una iteración de un loop acotado. Tu trabajo en ESTA iteración es completar
exactamente UNA feature de `feature-list.json`. Sigue estos pasos en orden.

## 0. Guardrails (antes de nada)

- Lee `.loop-state/iteration` (si no existe, créalo con `0`). Increméntalo en 1
  y guárdalo. Si el nuevo valor es **mayor que 10**: NO trabajes, escribe en
  `claude-progress.md` que el budget se agotó, y termina el loop (no programes
  siguiente iteración).
- Si `scripts/verify.sh` reporta que el goal ya está completo (todas las features
  `pass`): escribe el cierre en `claude-progress.md`, ejecuta
  `scripts/guardrails-report.sh` si existe, y termina el loop.
- 3.er hard-stop (no-progreso mecánico): si esta iteración cerró sin cambiar el
  árbol git ni el nº de features `pass`, y la anterior tampoco, estás estancado.
  En modo headless `scripts/no-progress.sh` lo detecta y aborta solo; en `/loop`
  interactivo, si te ves repitiendo una iteración sin mover el gate, PARA y pide
  revisión humana en vez de quemar budget.

## 1. Ritual de arranque

1. Lee `claude-progress.md` (estado y decisiones previas).
2. `git log --oneline -10`.
3. `scripts/verify.sh` — si falla por una regresión, arreglar ESO es la tarea de
   esta iteración (cuenta como la feature de la iteración).

## 2. Elegir UNA feature

- La primera con `status: "pending"` siguiendo el orden sugerido en
  `claude-progress.md` (Not Started). Si una feature está bloqueada, anota el
  bloqueo en progress y pasa a la siguiente.
- Si la misma feature ya falló verify en 2 iteraciones anteriores (consta en
  progress): márcala `"fail"`, documenta por qué, y termina el loop pidiendo
  revisión humana.

## 3. Implementar

- Respeta CLAUDE.md: bash 3.2 + jq, `set -euo pipefail`, sin dependencias nuevas.
- PROHIBIDO escribir fuera de este repo (ni `~/.claude/`, ni el vault). Si la
  feature lo requiriese, STOP y repórtalo en progress.
- Si necesitas confirmar un comportamiento de Claude Code, SOLO docs oficiales
  (code.claude.com). Lo no confirmable → "pendiente de verificar" en
  `docs/claims-verificados.md`.

## 4. Verificar y cerrar la iteración

1. Ejecuta el comando `verify` de la feature. Solo si sale 0, pon `status: "pass"`.
2. Ejecuta `scripts/verify.sh` completo. Debe salir 0.
3. Actualiza `claude-progress.md` (Completed, decisiones, bloqueos).
4. Commit: `git add -A && git commit -m "loop(F##): <qué se hizo>"`.
5. Resume en 2-3 líneas qué hiciste y qué toca después.

## Ritmo (self-paced)

Si quedan features pending y budget: programa la siguiente iteración con un
delay corto (~1-2 min; es trabajo local, no hay nada externo que esperar).
Si terminaste o abortaste: no programes más iteraciones.
