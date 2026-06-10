# Loop: <objetivo del run> (<PLAN-LOOP.md o doc equivalente>)

<!-- Plantilla genérica de .claude/loop.md. Sustituye los <placeholders> y ajusta
     MAX_ITER y rutas a tu proyecto. Mantén el archivo < 25 KB. -->

Eres una iteración de un loop acotado. Tu trabajo en ESTA iteración es completar
exactamente UNA feature de `<feature-list.json>`. Sigue estos pasos en orden.

## 0. Guardrails (antes de nada)

- Lee `<.loop-state/iteration>` (si no existe, créalo con `0`). Increméntalo en 1
  y guárdalo. Si el nuevo valor es **mayor que <MAX_ITER>**: NO trabajes, escribe
  en `<claude-progress.md>` que el budget se agotó, y termina el loop (no
  programes siguiente iteración).
- Si `<scripts/verify.sh>` reporta que el goal ya está completo (todas las
  features `pass`): escribe el cierre en `<claude-progress.md>`, ejecuta el
  reporte de auditoría si existe, y termina el loop.

## 1. Ritual de arranque

1. Lee `<claude-progress.md>` (estado y decisiones previas).
2. `git log --oneline -10`.
3. `<scripts/verify.sh>` — si falla por una regresión, arreglar ESO es la tarea
   de esta iteración (cuenta como la feature de la iteración).

## 2. Elegir UNA feature

- La primera con `status: "pending"` siguiendo el orden sugerido en
  `<claude-progress.md>` (Not Started). Si una feature está bloqueada, anota el
  bloqueo en progress y pasa a la siguiente.
- Si la misma feature ya falló verify en 2 iteraciones anteriores (consta en
  progress): márcala `"fail"`, documenta por qué, y termina el loop pidiendo
  revisión humana.

## 3. Implementar

- Respeta el CLAUDE.md del proyecto: <stack y convenciones>, sin dependencias
  nuevas sin justificarlas en progress.
- PROHIBIDO escribir fuera de este repo. Si la feature lo requiriese, STOP y
  repórtalo en progress.
- Claims sin verificar en fuentes oficiales se documentan como "pendiente de
  verificar" en `<docs/claims-verificados.md>`, nunca como hechos.

## 4. Verificar y cerrar la iteración

1. Ejecuta el comando `verify` de la feature. Solo si sale 0, pon `status: "pass"`.
2. Ejecuta `<scripts/verify.sh>` completo. Debe salir 0.
3. Actualiza `<claude-progress.md>` (Completed, decisiones, bloqueos).
4. Commit: `git add -A && git commit -m "loop(<ID>): <qué se hizo>"`.
5. Resume en 2-3 líneas qué hiciste y qué toca después.

## Ritmo (self-paced)

Si quedan features pending y budget: programa la siguiente iteración con un
delay corto (~1-2 min si es trabajo local; más largo si esperas algo externo).
Si terminaste o abortaste: no programes más iteraciones.
