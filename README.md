# loop-skill — Harness de loops de coding acotados

Harness reutilizable para ejecutar loops autónomos de Claude Code con
guardrails: una feature por iteración, gate ejecutable que decide pass/fail,
budget duro de iteraciones y progress file persistente.

**Stack:** bash + jq + markdown — cero frameworks, cero dependencias pesadas, así que
se copia a cualquier repo y corre en cualquier sitio (probado en macOS bash 3.2).

Fuente de verdad de diseño: `AI Agent Loops de Coding en 2026….md`.
Spec: `SPEC.md`. Plan del run activo: `PLAN-LOOP.md`.

## Empezar rápido

**¿Quieres montar este harness en TU repo?** (es el caso principal). La vía fácil es
pedírselo a Claude Code en una sesión abierta en tu proyecto, con cualquiera de estas
frases:

> «Monta el harness de loops en este repo» · «Prepara este repo para un loop» ·
> «Quiero que Claude programe solo en bucle» · «Diseña el loop para esta app»

Eso dispara la skill [`loop-harness`](skills/loop-harness/SKILL.md), que trabaja en 3
fases y deja el repo listo para lanzar:

1. **Diseño** — te entrevista hasta convertir tu backlog en una `feature-list.json`
   donde **cada feature tiene un comando `verify` (exit 0 = hecha)**. Clasifica el
   "done" de cada feature (objetivo/CLI · servicio/runtime · UI/visual) y elige su
   estrategia de verificación.
2. **Bootstrap** — copia el gate (`scripts/verify.sh`), las plantillas y crea el estado
   (`.loop-state/`, `claude-progress.md`), ajustados a tu stack y tu budget.
3. **Lanzamiento** — arranca el loop (`/loop`) y te explica cómo volver al run.

**Instalar la skill** (para que Claude Code la ofrezca en cualquier repo): cópiala a
`~/.claude/skills/loop-harness/` o instálala como plugin. Es autocontenida (lleva sus
`templates/` y `scripts/` dentro), no depende de este repo.

**Manual (sin la skill):** copia `templates/` + `scripts/` a tu repo, renombra los
`*.template.*` a su destino, sustituye los `<placeholders>` y rellena `feature-list.json`
con tus features reales. Regla de oro: si una feature no tiene `verify` automatizable,
pártela hasta que lo tenga.

**¿Solo quieres ver cómo funciona este repo?** Clónalo y, en una sesión de Claude Code
abierta aquí, escribe `/loop` (usa `.claude/loop.md`). `scripts/verify.sh` es el gate que
decide cuándo el run terminó.

## Estructura

| Ruta | Qué es |
|---|---|
| `feature-list.json` | Checklist verificable: cada feature lleva un comando `verify` (exit 0 = pass) |
| `claude-progress.md` | Memoria entre iteraciones (Completed / In Progress / decisiones) |
| `.claude/loop.md` | Instrucciones de cada iteración (lo usa bare `/loop`) |
| `.loop-state/iteration` | Contador del budget (máx 10 por run) |
| `scripts/verify.sh` | El gate: schema, lint, budget y re-verificación de cada pass |
| `scripts/preflight.sh` | Ritual de arranque automatizado |
| `scripts/no-progress.sh` | 3.er hard-stop: aborta si N iteraciones no cambian árbol ni `pass` |
| `scripts/guardrails-report.sh` | Audit trail post-run (iteraciones, commits, features por estado) |
| `scripts/setup-dev.sh` | Detección del toolchain (shellcheck, bats) con instrucciones |
| `scripts/loop-local.sh` | Loop Ralph headless acotado |
| `templates/` | Plantillas (`*.template.*`) para montar el harness en otro repo a mano |
| `skills/loop-harness/` | Skill empaquetable (autocontenida) que bootstrapea todo esto |
| `docs/` | `claims-verificados.md` (claims del playbook vs docs oficiales) y notas del run |
| `tests/` | Tests bats del gate (`verify.bats`) |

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

## Loop engineering: qué primitivas cubre este harness

*Loop engineering* es la disciplina de **diseñar el loop que promptea al agente**, en
vez de promptear al agente directamente. El campo fija una taxonomía de 5 primitivas
+ memoria; este harness es deliberadamente single-agent / single-worktree y cubre un
subconjunto consciente (honestidad de alcance):

| Primitiva | ¿La cubre? | Cómo / por qué no |
|---|---|---|
| **Automations** (loops, schedules) | ✅ Sí | `/loop` + `.claude/loop.md`, `scripts/loop-local.sh`, Desktop scheduled task |
| **Skills** | ✅ Sí | el propio harness es la skill `loop-harness` (bootstrap + lanzamiento) |
| **State / memory** | ✅ Sí | `claude-progress.md` (handoff entre iteraciones) + `feature-list.json` (estado verificable) |
| **Plugins / MCP** | 🟡 Parcial | la skill se empaqueta como plugin; verify de UI vía Playwright / Claude in Chrome MCP es opcional (SKILL.md Fase 1), no orquestación MCP general |
| **Worktrees** (paralelo) | ❌ No (alcance) | secuencial-acotado por diseño (`SPEC.md` no-goals: sin autonomía multi-día). Expansión "next-tier" documentada, no adoptada |
| **Sub-agents** (N en paralelo) | ❌ No (alcance) | el cuello sería *review bandwidth*; el harness lo evita a propósito |

Las primitivas no cubiertas (worktrees, sub-agents paralelos, watchdog Hermes) son
**expansión de alcance, no deuda**. Ver `docs/novedades-2026-06-21.md` §5–§7.

## Los 3 hard-stops (budget de coste)

El consenso de loop engineering fija **tres** topes *pre-ejecución*, no monitorización
(*"si tu guardrail es monitorizar, no tienes un guardrail"*). Este harness implementa:

1. **Máx iteraciones (duro)** — contador en `.loop-state/iteration`; `scripts/verify.sh`
   **falla** si se supera (10 por defecto). Con test bats de ello.
2. **No-progreso mecánico (duro)** — `scripts/no-progress.sh` aborta si N iteraciones
   consecutivas no cambian el árbol git ni el nº de features `pass` (F15). No depende de
   que el agente anote sus fallos: es mecánico.
3. **Techo de coste (proxy documentado)** — Claude Code no expone un gate de tokens/$ por
   run nativo. El proxy es **iteraciones × modelo**: fija el budget de iteraciones en la
   Fase 1 pensando en el coste por iteración del modelo en uso. Un techo de $ real va en la
   capa de orquestación (rate-limit / credential pool), fuera de Claude Code.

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

## Cómo lo invoca Claude Code

Este repo está pensado para que un agente (Claude Code y similares) lo consuma sin
fricción: la skill `loop-harness` es autodescriptiva (frontmatter `name` + `description`
con frases de activación), el gate es un único comando (`scripts/verify.sh`, exit 0 =
verde) y todo el estado vive en ficheros de texto (`feature-list.json`,
`claude-progress.md`). Un agente puede leer el estado, completar una feature, verificar
y commitear sin contexto previo de la conversación.

## Licencia

MIT — ver [`LICENSE`](LICENSE). Úsalo, cópialo y adáptalo libremente.
