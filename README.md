# loop-skill — Harness de loops de coding acotados

Harness reutilizable para ejecutar loops autónomos de Claude Code con
guardrails: una feature por iteración, gate ejecutable que decide pass/fail,
budget duro de iteraciones y progress file persistente.

Fuente de verdad de diseño: `AI Agent Loops de Coding en 2026….md`.
Spec: `SPEC.md`. Plan del run activo: `PLAN-LOOP.md`.

## Estructura

| Ruta | Qué es |
|---|---|
| `feature-list.json` | Checklist verificable: cada feature lleva un comando `verify` (exit 0 = pass) |
| `claude-progress.md` | Memoria entre iteraciones (Completed / In Progress / decisiones) |
| `.claude/loop.md` | Instrucciones de cada iteración (lo usa bare `/loop`) |
| `.loop-state/iteration` | Contador del budget (máx 10 por run) |
| `scripts/verify.sh` | El gate: schema, lint, budget y re-verificación de cada pass |
| `scripts/preflight.sh` | Ritual de arranque automatizado |
| `scripts/setup-dev.sh` | Detección del toolchain (shellcheck, bats) con instrucciones |
| `scripts/loop-local.sh` | Loop Ralph headless acotado |
| `templates/` | Plantillas para montar el harness en otro repo |
| `skills/loop-harness/` | Skill empaquetable que bootstrapea todo esto |

## Modos de ejecución: cuándo usar cada uno

| Modo | Cuándo | Cómo |
|---|---|---|
| `/loop` interactivo (**recomendado**) | Estás delante; quieres poder parar con Esc y ver cada iteración | Bare `/loop` en una sesión en este repo (usa `.claude/loop.md`) |
| `/goal` (driver por condición) | El fin es una condición verificable y prefieres que la sesión itere sola hasta cumplirla | `/goal "scripts/verify.sh imprime GOAL COMPLETO"` (ver caveats abajo) |
| Headless local | Run desatendido corto en esta máquina | `scripts/loop-local.sh [max_iter]` (cap 10, log en `loop.log`) |
| Desktop / cloud scheduled tasks | Tareas recurrentes largas sin terminal abierta | Scheduled task que abre sesión en este repo con el mismo prompt |

En los cuatro modos mandan los mismos guardrails: budget en
`.loop-state/iteration`, deny rules de `.claude/settings.json`, y solo
`scripts/verify.sh` autoriza `status: "pass"`.

### `/goal` como driver alternativo

`/goal` (Claude Code v2.1.139+) mantiene la sesión trabajando hasta cumplir una
condición, evaluada al final de cada turno. Encaja con este harness porque su
cierre ya es una condición verificable. Sustituye al **driver** del loop (`/loop`),
no al **gate** (`scripts/verify.sh` sigue siendo la única autoridad de `pass`).
Caveats verificados (`docs/claims-verificados.md` → `/goal`):

- El evaluador de `/goal` **NO ejecuta tools ni lee ficheros**: solo juzga lo que
  ya está en el transcript. La salida de `scripts/verify.sh` debe quedar impresa en
  la conversación en cada vuelta para que pueda cerrar el goal.
- Condición **≤ 4.000 chars**; **1 goal por sesión**; requiere el trust dialog
  aceptado y no funciona con `disableAllHooks`.

## Prompt de arranque (sesión fresca)

```
Lee CLAUDE.md, PLAN-LOOP.md y claude-progress.md. Ejecuta scripts/verify.sh y
confírmame en 3 líneas el estado base (features pass/pending, iteración actual).
Si está verde, lanza el loop con:

/loop

(bare /loop usa .claude/loop.md). Respeta el budget de 10 iteraciones y las
abort conditions de PLAN-LOOP.md. Al terminar el run, pega el resumen de
scripts/guardrails-report.sh si existe, o un resumen manual de git log.
```

## Ciclo de un run

1. `scripts/preflight.sh` — estado base en una pantalla.
2. Loop (cualquier modo): cada iteración completa UNA feature, la verifica,
   actualiza progress y commitea `loop(F##): …`.
3. Al agotar budget o completar el goal: revisar `git log`, progress y
   `scripts/guardrails-report.sh`. Si quedan features: `echo 0 > .loop-state/iteration`
   y segundo run con contexto fresco.

## Montar el harness en otro repo

Usa la skill `skills/loop-harness/SKILL.md` (o copia `templates/` a mano y
sustituye los placeholders). Regla de oro del checklist: si una feature no
tiene `verify` automatizable, redáctala hasta que lo tenga o pártela.
