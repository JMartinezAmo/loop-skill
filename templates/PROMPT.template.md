# PROMPT — iteración de loop ralph headless

<!-- Plantilla para `claude -p "$(cat PROMPT.md)"` en un loop tipo loop-local.sh.
     Sustituye los <placeholders>. Mantenlo corto: cada iteración arranca con
     contexto fresco y este prompt es TODO lo que sabe. -->

## Objetivo de esta iteración

Completa exactamente UNA feature `pending` de `<feature-list.json>`. Una y solo
una. Si no puedes cerrarla entera, deja el repo en verde y documenta el parcial.

## Contexto mínimo a leer (en este orden, antes de tocar nada)

1. `<claude-progress.md>` — estado, decisiones previas, orden sugerido.
2. `git log --oneline -10`.
3. `<scripts/verify.sh>` — si está rojo, arreglar ESO es tu tarea de hoy.
4. `<feature-list.json>` — la primera feature `pending` según el orden sugerido.

## Qué NO hacer

- NO toques más de una feature.
- NO marques `status: "pass"` sin que el comando `verify` de la feature salga 0.
- NO escribas fuera de este repo.
- NO uses `git push`, `sudo`, `rm -rf`, ni añadas dependencias nuevas.
- NO inventes comportamientos de herramientas: lo no verificado en docs
  oficiales va a `<docs/claims-verificados.md>` como "pendiente de verificar".

## Formato de salida (al final de la iteración)

1. Ejecuta `<scripts/verify.sh>` y pega sus 3 últimas líneas.
2. Commit: `git add -A && git commit -m "loop(<ID>): <qué se hizo>"`.
3. Actualiza `<claude-progress.md>` (Completed / In Progress / bloqueos).
4. Resumen en 2-3 líneas: qué hiciste, qué verify lo prueba, qué toca después.
