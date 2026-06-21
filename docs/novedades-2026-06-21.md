# Novedades de loop engineering (22-may → 21-jun 2026) vs. el repo

> Comparación entre la investigación `~/.hermes/research-2026-06-21-loop-engineering.md`
> (ventana estricta de 30 días) y el estado actual de este harness.
> Fecha del análisis: 2026-06-21. **No se ejecutó nada**: solo lectura y comparación.
> Este documento es insumo para decidir "lo siguiente", no un plan cerrado.

## TL;DR

El diseño del repo está **bien fundado y ~80% alineado con el SOTA actual**. El
playbook de diseño (`AI Agent Loops…md`) ya es de junio 2026 y captura casi todo
lo que la investigación nueva consolida. La investigación sobre todo **confirma y
afila**; aporta pocas cosas genuinamente nuevas. Las diferencias reales, ordenadas
por impacto:

| # | Delta | Severidad | ¿En alcance actual? |
|---|---|---|---|
| 1 | **Sin self-verify end-to-end para UI**: el gate re-ejecuta comandos estáticos/CLI; no hay historia para verificación de navegador/visual (Boris tip 5, Playwright MCP) | 🔴 | Sí, para la skill genérica |
| 2 | **Falta el 3.º hard-stop: budget de tokens/$**. El repo solo capa iteraciones | 🔴 | Sí |
| 3 | **Evaluator = script determinista, no agente**. Correcto para CLI; insuficiente para calidad subjetiva (diseño/UX) | 🟡 | Sí, para la skill genérica |
| 4 | **`/goal` no se usa**, aunque la condición de cierre del harness (`verify.sh` verde + 0 pending) encaja exacto con su modelo | 🟡 | Sí, mejora directa |
| 5 | **"Loop engineering" como término / 5 primitivas (+memoria)** como taxonomía: el repo cubre un subconjunto single-agent | 🟡 | Naming sí; primitivas = expansión |
| 6 | **Cobertura Hermes ausente**: `cronjob no_agent=True` (watchdog cero-tokens), `delegate_task_async`, `memory` tool, self-improving loop | 🟡 | Expansión (hoy fuera de alcance explícito) |
| 7 | **Worktrees paralelos + N agentes** (port-assignment, db-branching, model-switching) | 🟢→🟡 | Expansión deliberadamente no adoptada |
| 8 | **Claims nuevos sin verificar** (Fable 5 long-horizon, "delete don't add" de Opus 4.6/4.8, etc.) | 🟢 | Disciplina del repo: anotar |

---

## Método

- **Investigación nueva**: 4 entradas Tier 1, 5 Tier 2, 9 Tier 3, 8 primitivos Hermes,
  13 asimetrías, 12 anti-patterns (AP1–AP12). Verificada con `web_extract`.
- **Repo comparado**: `skills/loop-harness/SKILL.md`, `SPEC.md`, `PLAN-LOOP.md`,
  `claude-progress.md`, `feature-list.json`, `scripts/verify.sh`, `scripts/loop-local.sh`,
  `.claude/loop.md`, `.claude/settings.json`, `docs/claims-verificados.md`, y el
  playbook de diseño.
- **Observación estructural**: el playbook de diseño ya contenía two-agent pattern,
  three-agent harness, ralph, worktrees, session ritual, economic guardrails,
  context rot, `/loop`+`/goal`, MAST/costes y Hermes. Por eso la mayor parte de la
  investigación es **validación**, no descubrimiento. El delta neto es pequeño y nítido.

---

## Dónde el repo YA está alineado (no tocar — es trabajo bien hecho)

Anclado a anti-patterns concretos de la investigación, con evidencia en el código:

- 🟢 **Many-small-bombs, no "Fat Man" (AP8).** Una feature por iteración + commit por
  iteración (`.claude/loop.md:42-46`, `CLAUDE.md`). Blast radius mínimo por diseño.
- 🟢 **Anti premature-victory (AP11).** `verify.sh` re-ejecuta el `verify` de **cada**
  feature en `pass` (`scripts/verify.sh:71-81`): no se puede declarar hecho sin
  evidencia ejecutable. Esto es exactamente el "coding agent solo toca `passes`".
- 🟢 **Coherence drift por handoffs, no por compaction (AP3).** "Varios runs cortos >
  un run eterno" + reset de contador + `claude-progress.md` como handoff estructurado
  (`PLAN-LOOP.md:14-16`). Coincide con *"structured handoffs cure coherence drift"*.
- 🟢 **Grader determinista = inmune a LLM-judge drift (AP6).** La investigación advierte
  que los evaluadores-LLM derivan con los upgrades de modelo. `verify.sh` es
  determinista y reproducible: **una fortaleza**, no un gap, para checks objetivos.
- 🟢 **Cost-boundary test real, no dashboard (AP12, parcial).** El gate **falla** si
  `iteration > MAX` (`scripts/verify.sh:54-69`) y hay test bats de ello
  (`tests/verify.bats`). Es un gate pre-ejecución, no monitorización.
- 🟢 **Action gate / deny-first.** `rm -rf`, `sudo`, escritura fuera del repo y vault
  denegados; `git push` en `ask` (`.claude/settings.json`). Coincide con el "action gate".
- 🟢 **Contra environmental overtrust.** `docs/claims-verificados.md`: nada del playbook
  se usa como hecho sin verificación en docs oficiales. Disciplina que ataca
  directamente el "README envenenada → plan de deploy".
- 🟢 **`/goal`, Monitor y Routines ya investigados** en `claims-verificados.md`
  (más actualizado que el playbook: v2.1.170 vs claims del playbook).

---

## Diferencias / gaps (ordenados por impacto)

### 🔴 1. Sin self-verify end-to-end para UI (Boris tip 5 + Playwright MCP)

- **Investigación**: Boris Cherny (8-jun) hace de "Make sure Claude has a way to
  self-verify end-to-end" uno de los 5 tips canónicos: web → Claude in Chrome; mobile
  → sim MCP; backend → arrancar el servidor entero. Anthropic (24-mar, re-citado) usa
  **Playwright MCP** en un evaluador que navega la página viva.
- **Repo**: `verify.sh` re-ejecuta el comando `verify` de cada feature. En este repo
  esos comandos son estructurales (`grep -q`, `jq -e`, `bash -n`, `test -x`) — correcto
  para shell+markdown. La skill (`SKILL.md` Fase 1) ya empuja verifies *runtime* de
  API/CLI (`curl … | grep -q 200`). Lo que **no existe** es historia para verificación
  de **navegador / visual / app levantada**.
- **Delta**: el modelo verify-command cubre estructura + API/CLI, pero no UI/visual.
  Para la skill genérica (bootstrapea harnesses de cualquier app, incluida UI/full-stack)
  esto es un hueco real.
- **Mejora propuesta**: en `SKILL.md` Fase 1, añadir una rama de diseño: *"¿el 'done' de
  alguna feature es visual/de navegador?"* → entonces el verify de esa feature debe
  invocar Playwright/Claude-in-Chrome MCP (o un smoke-test que arranque el servidor),
  no un `grep`. Documentar el patrón "init.sh arranca server + e2e" del playbook §5.

### 🔴 2. Falta el tercer hard-stop: budget de tokens/dólares

- **Investigación**: consenso mayo-junio = **3 hard stops** (max-iteration + no-progress
  + **token/dollar ceiling**), pre-ejecución. Casos: Uber capó $1.500/mes/eng y quemó
  el anual en 4 meses; retry loop de $4.200; *"if your guardrail is monitoring, you
  don't have a guardrail"* (AP4, AP12).
- **Repo**: tiene **dos** de los tres. (a) max-iteration: ✅ duro, en `verify.sh` + bats.
  (b) no-progress: ✅ parcial pero **blando** — regla de "misma feature falla 2 veces →
  `fail`" (`.claude/loop.md:28-30`), que depende de que el agente anote honestamente los
  fallos en progress, no es mecánico. (c) token/$: ❌ **ausente por completo**.
- **Delta**: el "budget" del repo es solo conteo de iteraciones. No hay techo de gasto.
- **Mejora propuesta**: Claude Code no expone un gate de $ por run nativo, pero se puede
  (1) documentar iteraciones×modelo como proxy de coste y fijarlo en la Fase 1 de la
  skill; (2) endurecer el no-progress a algo mecánico (p.ej. el gate compara el hash de
  `git diff` entre iteraciones y aborta si N iteraciones no cambian árbol ni `passes`);
  (3) si se adopta Hermes, ahí sí hay control de coste vía rate-limit/credential pool.

### 🟡 3. El "evaluator separado" es un script, no un agente

- **Investigación**: el maker-checker split se confirma como ley, pero el checker SOTA
  para **calidad subjetiva** es un **agente separado** con su propio contexto, Playwright
  MCP y rúbrica granular, 5-15 iteraciones (Anthropic 18-may/24-mar; Osmani: *"too nice
  grading its own homework"*).
- **Repo**: `SPEC.md:13-14` y `claims-verificados.md:62-64` adoptan **solo el principio**
  (evaluator ≠ generator) vía `verify.sh` determinista. No hay agente evaluador.
- **Delta**: para el dominio propio del repo (construir scripts), determinista es
  correcto e incluso superior (ver 🟢 AP6). Para la pretensión amplia de la skill
  (bootstrapear harnesses de UI/full-stack), un gate solo-determinista se queda corto:
  no puntúa diseño, originalidad ni "se ve y funciona como producto".
- **Mejora propuesta**: que la skill **ofrezca dos modos de evaluator** y guíe la
  elección en Fase 1 — *¿el "done" es objetivamente checkeable (tests/lint/build →
  gate determinista, lo actual)?* vs *¿es subjetivo (diseño/UX → evaluador-agente +
  rúbrica + Playwright)?* Mantener el determinista como default; añadir el agente como
  rama opcional documentada, no como reescritura.

### 🟡 4. `/goal` no se usa, pese a encajar exacto con el modelo del harness

- **Investigación**: `/goal` es "el primitivo industrial de goal-persistence del mes"
  (Claude Code v2.1.139+). Encaja "cuando el fin es una condición verificable".
- **Repo**: ya lo tiene **documentado y verificado** (`claims-verificados.md:28-37`:
  evaluador Haiku, ≤4000 chars, headless con `-p`), pero el harness corre con `/loop` +
  contador manual en `.loop-state/iteration`. La condición de cierre del repo
  ("`verify.sh` sale 0 y 0 features pending") es **literalmente** una completion
  condition de `/goal`.
- **Delta**: se mantiene una rueda hecha a mano (loop + contador) donde existe un
  primitivo productizado que hace lo mismo.
- **Mejora propuesta**: evaluar `/goal "scripts/verify.sh imprime GOAL COMPLETO"` como
  modo de lanzamiento alternativo en `SKILL.md` Fase 3. **Caveat ya verificado**: el
  evaluador de `/goal` no ejecuta tools — solo juzga el transcript; habría que asegurar
  que la salida de `verify.sh` quede en la conversación. No sustituye al gate; sustituye
  al *driver* del loop.

### 🟡 5. "Loop engineering" como término y las 5 primitivas (+memoria)

- **Investigación**: el mes nombra la disciplina (Osmani/Steinberger/Cherny 7-8 jun:
  *"no prompteas al agente; diseñas loops que promptean al agente"*) y fija una taxonomía
  de **5 primitivas + memoria**: automations, worktrees, skills, plugins/MCP, sub-agents,
  state/memory — con mapeo Claude Code ↔ Codex ↔ Hermes.
- **Repo**: cubre automations (`/loop`, `loop-local`), skills (el harness ES una skill),
  state/memory (`claude-progress.md`). **No** cubre worktrees, sub-agents ni plugins/MCP.
  Es un harness single-agent, single-worktree — un subconjunto consciente.
- **Delta**: naming (la skill dice "harness de loops"; el campo ahora dice "loop
  engineering") + cobertura parcial de primitivas.
- **Mejora propuesta (barata)**: alinear vocabulario en `SKILL.md`/`README.md` con
  "loop engineering" y declarar explícitamente qué primitivas cubre y cuáles no (honestidad
  de alcance). Las primitivas faltantes (worktrees/sub-agents/MCP) son expansión — ver 6 y 7.

### 🟡 6. Cobertura Hermes ausente (el entorno del usuario ES Hermes)

- **Investigación**: sección entera de primitivos nativos Hermes con ventaja real en
  monitoring/watchdog: **`cronjob(no_agent=True)`** = watchdog cero-LLM (empty stdout =
  silent tick), `delegate_task_async` (#5586, 16-jun), `process` background, **`memory`
  tool** cross-session, y **self-improving loop** (el cron parchea sus propios skills/memory).
- **Repo**: 100% Claude Code. Pero la investigación vive en `~/.hermes/`, el usuario tiene
  `~/.hermes/config.yaml`, y el playbook de diseño ya lista Hermes. La asimetría clave:
  Hermes tiene un **watchdog de coste cero en tokens** que el repo no puede replicar (en
  Claude Code cualquier `/loop` paga un LLM call por iteración).
- **Delta**: el harness no aprovecha primitivos de loop más baratos/duraderos disponibles
  en el entorno del propio usuario.
- **Mejora propuesta**: **decisión de alcance, no acción inmediata.** Opciones: (a) seguir
  Claude-only (lo que `SPEC.md` no-goals implica hoy); (b) hacer la skill *dual-target*
  con una sección "equivalente en Hermes" por primitiva; (c) tomar prestado solo el patrón
  watchdog `no_agent` como script de monitorización barata. Recomiendo decidir esto antes
  de tocar nada — afecta a toda la arquitectura.

### 🟢→🟡 7. Worktrees paralelos + N agentes (Cole Medin operacionalizado)

- **Investigación**: `claude --worktree issue-10`, port-assignment por nombre de worktree,
  **database branching** (Neon) por worktree, `node_modules` upfront, model-switching
  (Haiku para barato). Stripe Minions: 1.300 PRs/semana. Boris tip 2: "dynamic workflows,
  cientos de agentes".
- **Repo**: single-worktree, single-feature secuencial — **deliberado** (`SPEC.md` no-goals:
  "No autonomía multi-día"). El cuello pasa a ser review bandwidth, que el repo evita por
  diseño.
- **Delta**: es expansión de alcance, no un bug. El repo eligió secuencial-acotado a
  conciencia y eso sigue siendo defendible (Steinberger AP10: muchos "subagents" se
  resuelven con paneles de terminal; minimalismo válido).
- **Mejora propuesta**: dejar como **opción "next-tier" documentada**, no adoptar aún.
  Si en el futuro se quiere paralelizar, el patrón Cole Medin (issue=spec, worktree por
  issue, review de contexto fresco, self-healing layer) es el blueprint a seguir.

### 🟢 8. Claims nuevos a verificar (disciplina del repo)

La investigación trae afirmaciones que, por la regla del repo, deben ir a
`claims-verificados.md` como "pendiente de verificar" hasta confirmarlas en docs oficiales:

- **"Claude Fable 5 para long-horizon agentic autonomy"** (Linas Substack) — el entorno
  confirma que Fable 5 existe; el claim de idoneidad para long-horizon está **sin verificar**.
- **"Opus 4.6 simplifica el harness; older patterns should be deleted, not added to"**
  (Anthropic 18-may/24-mar). Tensión de diseño directa con este repo (que añade ceremonia).
  Con Opus 4.8 (modelo actual) la pregunta se agudiza: ¿cuánto scaffolding es reducible?
- **Boris 5 tips (8-jun)** y **5 precepts de Forbes (17-jun)** — útiles como checklist; no
  son "docs oficiales" pero sí fuentes primarias citables.
- **Codex `/goal` cap 4.000 chars** — coincide con el cap de `/goal` de Claude ya verificado.
- **Primitivos Hermes** (cronjob/no_agent, async_delegation, memory tool) — verificados en
  docs Nous Research en la investigación, pero fuera de `code.claude.com`; anotar como
  "verificado en fuente del producto Hermes, no Claude Code".

---

## Discrepancias internas del repo a reconciliar (menores)

- El **playbook de diseño** (`AI Agent Loops…md` §6, líneas ~316/324) aún dice
  *"`/loop` … expiración automática a 3 días"*. `claims-verificados.md:11` ya lo
  **corrigió a 7 días** ("Seven-day expiry"). El playbook es "fuente de verdad" pero está
  desactualizado en este punto: o se anota la corrección en el playbook, o se deja claro
  que `claims-verificados.md` lo sobreescribe.
- El playbook §6 describe Scheduled Tasks Desktop en `~/.claude/scheduled-tasks/<task>/SKILL.md`
  — coincide con `claims-verificados.md:14`. OK, sin conflicto.

---

## Preguntas abiertas para decidir "lo siguiente"

El delta real se reduce a **una bifurcación de alcance** que conviene resolver antes de
tocar código:

1. **¿El harness sigue siendo Claude-only y single-agent**, y solo cerramos los gaps
   🔴 (self-verify UI + budget de $) y 🟡-4 (`/goal`) dentro de ese marco? — Camino
   conservador, alto retorno, coherente con `SPEC.md` actual.
2. **¿O expandimos** hacia las primitivas que faltan (evaluador-agente para UI, worktrees
   paralelos, dual-target Hermes con watchdog cero-tokens)? — Mayor alcance, reescribe
   parte de `SPEC.md` no-goals.

Recomendación para la sesión de decisión: cerrar primero 🔴-1, 🔴-2 y 🟡-4 (son mejoras
in-scope de alto impacto y bajo riesgo), y tratar 🟡-6/7 (Hermes, paralelo) como una
decisión de producto separada, no como deuda.
