---
name: loop-harness
description: Bootstrapea un harness de loops de coding acotados (feature-list verificable, verify gate, budget de iteraciones, progress file) en cualquier repo. Usar cuando el usuario quiera montar un loop autónomo tipo Ralph/ /loop sobre un proyecto, "prepara este repo para un loop", "monta el harness de loops", o quiera convertir un backlog en features verificables.
---

# loop-harness — bootstrap del harness de loops

Prepara un repo para ejecutar loops de coding acotados: una feature por
iteración, gate ejecutable que decide pass/fail, budget duro de iteraciones y
progress file persistente.

## Qué monta

1. **Checklist verificable** — `feature-list.json` (desde
   `templates/feature-list.template.json`): cada feature con `id`, `title`,
   `detail`, `status` y un comando `verify` cuyo exit 0 es la ÚNICA forma de
   marcar pass.
2. **Progress file** — `claude-progress.md` (desde
   `templates/claude-progress.template.md`): Completed / In Progress /
   Not Started / Known Issues / Architecture Decisions.
3. **Instrucciones del loop** — `.claude/loop.md` (desde
   `templates/loop.template.md`): ritual de arranque, una-feature-por-iteración,
   verify gate, commit por iteración, budget y abort conditions.
4. **Estado del loop** — `.loop-state/` con el contador de iteraciones.
5. **Gate** — adapta `scripts/verify.sh` de este harness: valida schema, lint,
   budget y re-ejecuta el `verify` de cada feature en pass.

## Pasos

1. Si el repo destino no tiene git: `git init` y commit inicial.
2. Copia las plantillas de `templates/` a sus rutas destino y sustituye los
   `<placeholders>` (MAX_ITER, rutas, stack del proyecto) preguntando al usuario
   lo que no sea deducible.
3. Convierte el backlog del usuario en features del checklist. Regla de oro:
   si una feature no tiene un comando `verify` automatizable, redáctala hasta
   que lo tenga o pártela.
4. Crea `.loop-state/` y deja el contador sin inicializar (lo crea la primera
   iteración).
5. Ejecuta el gate adaptado: debe salir 0 (verde con todo pending) antes de
   lanzar ningún loop.

## Modos de ejecución (elige según el caso)

- **`/loop` en sesión interactiva (recomendado)** — bare `/loop` usa
  `.claude/loop.md`; self-paced, hereda permisos de la sesión, se para con Esc.
- **Headless (`scripts/loop-local.sh` + `templates/PROMPT.template.md`)** —
  Ralph acotado con `claude -p`, para runs desatendidos cortos; cap duro de
  iteraciones, log y checkpoint commit por iteración.
- **Claude Desktop / cloud** — para tareas largas sin terminal; misma
  estructura de harness, el loop lo gestiona la app.

## Guardrails que el bootstrap nunca relaja

- Budget duro de iteraciones (el gate falla si se supera).
- Solo el gate autoriza `status: "pass"` (evaluator separado del generator).
- Prohibido escribir fuera del repo destino, `git push`, `sudo`, `rm -rf`.
- Una feature por iteración, commit por iteración.

> Nota: esta skill vive en el repo loop-skill y se copia al vault A MANO.
> El loop que la construye tiene prohibido escribir en el vault.
