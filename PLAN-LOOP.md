# PLAN-LOOP — Run 3: el loop pone el harness al día con el SOTA de loop engineering

> Runs 1 y 2 (CERRADOS, 2026-06-10): construyeron el harness (F01–F13). Historia en
> `claude-progress.md`. Este plan es el **run activo**.
> Diseñado el 2026-06-21 a partir de `docs/novedades-2026-06-21.md` (gap analysis de la
> investigación de loop engineering 22-may→21-jun). **Planificado, NO lanzado**: esta
> sesión deja todo listo; el loop se ejecuta en una sesión de programación aparte.

## Goal (verificable)

`scripts/verify.sh` exit 0 con **todas** las features de `feature-list.json` en
`status: "pass"` (F01–F20). El gate re-ejecuta el `verify` de cada feature pass: no hay
forma de declarar el goal completo sin evidencia ejecutable. F01–F13 ya están pass; el
run cierra F14–F20.

## Alcance del Run 3 (qué entra y qué NO)

Cierra los gaps **in-scope y de alto impacto** del gap analysis, manteniendo el harness
Claude-only / single-agent (coherente con `SPEC.md`). Cola de features (orden sugerido):

| Feature | Cierra | Tipo |
|---|---|---|
| **F14** — modelo de verify extendido (runtime/UI/evaluador-agente) | 🔴 self-verify e2e + evaluador-agente | doc skill |
| **F15** — 3.er hard-stop: no-progreso mecánico (`scripts/no-progress.sh`) | 🔴 budget (parte mecánica) | código |
| **F16** — `/goal` como driver de lanzamiento alternativo | 🟡 | doc |
| **F17** — vocabulario "loop engineering" + tabla de primitivas + 3 hard-stops | 🟡 + 🔴 (parte doc) | doc |
| **F18** — claims-verificados: novedades junio "pendiente de verificar" | 🟢 | doc |
| **F19** — reconciliar expiración `/loop` 3→7 días en el playbook | discrepancia interna | doc |
| **F20** — cierre: dry-run report + progress | cierre del run | proceso |

**Diferido a una decisión de producto separada (NO en este run):**

- 🟡 Hermes dual-target (cron `no_agent=True` watchdog cero-tokens, `delegate_task_async`,
  `memory` tool, self-improving loop). Reescribiría los no-goals de `SPEC.md`.
- 🟡 Worktrees paralelos + N agentes (port-assignment, db-branching, model-switching).

Razón: ambos son expansión de alcance, no deuda. Ver `docs/novedades-2026-06-21.md` §6/§7.

## Budget y checkpoints

- **Máx 10 iteraciones** por run. Contador en `.loop-state/iteration` (lo gestiona el loop
  según `.claude/loop.md`; `verify.sh` falla si se supera). 7 features / 10 iteraciones deja
  margen para los fixes de las dos pesadas (F14 doc extensa, F15 código nuevo).
- **Una feature por iteración**, commit obligatorio: `loop(F##): <descripción>`.
- **Reset del contador al arrancar**: `echo 0 > .loop-state/iteration` (está en 3 por el run 2).

## Abort conditions (paran el loop, no se negocian)

1. Iteración > 10.
2. La misma feature falla su verify en 2 iteraciones → status `fail` + revisión humana.
3. Cualquier necesidad de escribir **fuera de este repo** — en particular el repo plugin
   `~/Projects/loop-harness`, `~/.claude` global o el vault. Los cambios de `SKILL.md` van
   a `skills/loop-harness/` **dentro de este repo** (copia de trabajo); portar al plugin es
   un paso MANUAL posterior, fuera del loop.
4. Necesidad de `git push`, `sudo`, `rm -rf` o dependencias nuevas no justificadas.

## Modo de ejecución

**Recomendado — `/loop` self-paced en sesión interactiva:** hereda los permisos de la sesión
y los deny rules de `.claude/settings.json`; se para con `Esc`; la task expira sola a los 7
días. Bare `/loop` usa `.claude/loop.md` automáticamente.

**Opción B — headless:** `scripts/loop-local.sh` (Ralph acotado, cap duro 10, log en
`loop.log`, checkpoint commit por iteración). Mismo `loop.md`, mismos guardrails.

## Prompt de arranque (sesión fresca de programación en esta carpeta)

```
Estás en el repo loop-skill (/Users/TCgrass/Projects/loop-skill). Vamos a ejecutar el Run 3
del loop-harness, que pone el harness al día con la investigación de loop engineering.

0. echo 0 > .loop-state/iteration   (reset del budget para un run fresco; está en 3)
1. Lee CLAUDE.md, PLAN-LOOP.md, claude-progress.md y docs/novedades-2026-06-21.md.
2. Ejecuta scripts/verify.sh y confírmame en 3 líneas el estado base: F01–F13 en pass y
   F14–F20 en pending (verify.sh VERDE, goal incompleto).
3. Si está verde, lanza el loop:

/loop

   (bare /loop usa .claude/loop.md). Una feature por iteración, orden F14→F20 (Not Started
   en claude-progress.md). Commit por iteración: loop(F##): <descripción>.
4. Respeta el budget de 10 iteraciones y las abort conditions de PLAN-LOOP.md. Los cambios
   de SKILL.md se hacen en skills/loop-harness/ DENTRO de este repo; NO escribas fuera de
   este repo (portar al repo plugin es un paso manual posterior).
5. Al terminar el run: pega el resumen de scripts/guardrails-report.sh y un git log --oneline.
```

## Qué mirar al volver

1. `scripts/verify.sh` — ¿verde? ¿goal completo (F01–F20 pass)?
2. `git log --oneline` — un commit por feature, mensajes `loop(F##): …`.
3. `claude-progress.md` — sección "Dry-run run 3", decisiones y bloqueos.
4. `.loop-state/iteration` — cuántas iteraciones consumió.
5. **Paso manual posterior (fuera del loop)**: portar los cambios netos de `skills/loop-harness/`
   al repo plugin `github.com/JMartinezAmo/loop-harness` + bump de versión en `plugin.json` + push.
