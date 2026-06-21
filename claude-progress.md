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
- [x] F09 (iter 10, 2026-06-10): tests/verify.bats — 4 tests del gate (seed limpio
  pasa, schema inválido falla, pass con verify roto falla, contador >10 falla).
  Sintaxis `nombre() { # @test` en vez de `@test "..."` porque @test rompe
  `bash -n` (verificado empíricamente) y el fallback sin bats lo exige.
  OJO: solo validados con bash -n; ejecución real con bats pendiente de instalar
  el toolchain (brew install bats-core). verify 0, gate verde.

## Run 1 — CERRADO (2026-06-10, budget 10/10 agotado)
- Resultado: 10 pass / 2 pending / 0 fail. Goal incompleto según lo previsto en
  PLAN-LOOP.md (12 features vs 10 iteraciones).
- Pendientes para run 2: F11 (claims-verificados ampliado), F12 (dry-run
  documentado). Para lanzarlo: `echo 0 > .loop-state/iteration` y sesión fresca
  con el prompt de PLAN-LOOP.md.
- Sin abort conditions disparadas: ninguna feature falló 2 veces, cero escrituras
  fuera del repo, cero push/sudo/rm -rf.

- [x] F11 (run 2, iter 1, 2026-06-10): docs/claims-verificados.md ampliado con 3 tablas
  nuevas verificadas contra docs oficiales (code.claude.com): /goal (v2.1.139+, wrapper
  de Stop hook prompt-based, evaluador Haiku, condición ≤4000 chars, headless con -p),
  Monitor tool (v2.1.98+, permisos de Bash, no Bedrock/Vertex/Foundry, no se restaura
  en --resume), Routines cloud (research preview, 3 triggers, mín 1h, fresh clone,
  sin prompts de permisos, cap diario). Claim "Monitor pendiente" movido a verificado.
  verify 0, gate verde (11 pass / 1 pending).

- [x] F12 (run 2, iter 2, 2026-06-10): dry-run del ciclo completo documentado (sección
  Dry-run abajo) con la salida real de guardrails-report.sh. Cierre del goal: 12/12 pass.
- [x] F13 (run 2, iter 3, 2026-06-10, a petición directa del usuario): skill
  loop-harness reescrita como paquete autocontenido — SKILL.md con 3 fases
  (entrevista de diseño → bootstrap → lanzamiento), 4 templates y 4 scripts
  embebidos en skills/loop-harness/. El verify.template.sh embebido incorpora
  el guard anti-recursión LOOP_VERIFY_NESTED (fix que en este repo sigue
  pendiente para run 3). Instalada en ~/.claude/skills/loop-harness/ con
  autorización explícita del usuario (escritura fuera del repo, hecha FUERA
  del contexto del loop).

## Dry-run (F12 — ciclo completo, 2026-06-10)

Salida real de `scripts/guardrails-report.sh` ejecutado en la iteración 2 del run 2,
con F12 aún pending (se marcó pass justo después; gate final 12/12 verde):

- Iteraciones consumidas: 2/10 (run 2; el run 1 agotó 10/10)
- Features: 11 pass / 1 pending / 0 fail (de 12) en el momento del report
- Commits acumulados con prefijo loop(): 11 (F01–F11)
- Ventana: 2026-06-10 08:45:17 +0200 → 2026-06-10 09:48:43 +0200
- Ciclo demostrado: preflight → feature → verify gate → commit → progress → report,
  dos runs, reset de contador entre runs, cero violaciones de guardrails
  (sin push/sudo/rm -rf, sin escrituras fuera del repo, budget respetado).

## Run 3 — PLANIFICADO (no lanzado, 2026-06-21)
- Diseñado a partir de `docs/novedades-2026-06-21.md` (gap analysis de la investigación de
  loop engineering 22-may→21-jun). Plan del run: `PLAN-LOOP.md`.
- Cierra los gaps in-scope de alto impacto; **difiere** Hermes dual-target y worktrees
  paralelos (decisión de producto separada, ver novedades §6/§7).
- **No lanzado en esta sesión** por indicación del usuario: solo se deja la planificación
  lista. El contador sigue en 3 (run 2); se resetea a 0 al arrancar el run.
- **Publicación**: los cambios de `SKILL.md` aterrizan en `skills/loop-harness/` (copia de
  trabajo en este repo). Portar al repo plugin (github.com/JMartinezAmo/loop-harness) +
  bump de versión + push es un paso MANUAL fuera del loop (ver Architecture Decisions 2026-06-10).

## Run 3 — EN CURSO (lanzado 2026-06-21, /loop self-paced)
Contador reseteado a 0 al arrancar. Una feature por iteración, commit `loop(F##):`.
- [x] F14 (iter 1): SKILL.md Fase 1 gana la subsección "Clasifica el 'done' de cada
  feature → su estrategia de verify": tabla con 3 ramas — (a) determinista/CLI (default),
  (b) servicio/runtime con patrón `init.sh` (arranca servidor + smoke e2e),
  (c) UI/visual/subjetivo vía Playwright / Claude in Chrome MCP o evaluador-agente con
  rúbrica (5-15 iters). Más guía de elección en la entrevista y "dos modos de evaluador".
  Cierra los gaps 🔴-1 (self-verify e2e, Boris tip 5) y 🟡-3 (evaluador-agente vs
  determinista) del gap analysis. verify 0, gate 14 pass / 6 pending.
- [x] F15 (iter 2): `scripts/no-progress.sh` — 3.er hard-stop MECÁNICO. Firma del
  estado = hash del árbol git commiteado + hash de cambios sin commitear + recuento
  de features `pass`; aborta (exit 3) si N (default 2, override `NO_PROGRESS_LIMIT`)
  iteraciones consecutivas no mueven la firma. Estado en `.loop-state/no-progress-{sig,count}`,
  subcomando `reset`. Cableado en `loop-local.sh` (reset al arrancar + chequeo tras el
  checkpoint commit de cada iteración → `break`) y mención en `.claude/loop.md`.
  Smoke test validó baseline→1/2→abort. Cierra el gap 🔴-2 (no-progreso, parte mecánica;
  el techo de tokens/$ no es nativo en Claude Code → queda como proxy documentado en F17).
  verify 0, gate 15 pass / 5 pending.
- [x] F16 (iter 3): `/goal` documentado como driver de lanzamiento alternativo en
  SKILL.md (Fase 3) y README.md (fila en la tabla de modos + subsección con caveats).
  Mensaje clave: `/goal` sustituye al *driver* (`/loop`), no al *gate* (`verify.sh`
  sigue siendo única autoridad de `pass`). Caveats verificados incluidos: el evaluador
  de `/goal` no ejecuta tools (la salida de verify.sh debe quedar en el transcript),
  condición ≤4000 chars, 1 goal/sesión, v2.1.139+. Cierra el gap 🟡-4. verify 0,
  gate 16 pass / 4 pending.
- [x] F17 (iter 4): vocabulario "loop engineering" adoptado en README.md y SKILL.md.
  README gana 2 secciones: tabla de las 5 primitivas + memoria (automations/skills/
  state ✅; plugins-MCP 🟡; worktrees/sub-agents ❌ por decisión de alcance, no deuda)
  y "Los 3 hard-stops" (máx-iteraciones duro, no-progreso mecánico F15, techo de coste
  como proxy iteraciones×modelo — Claude Code no tiene gate de $ nativo). Cierra el gap
  🟡-5 (naming + honestidad de alcance) y nombra los 3 hard-stops del 🔴-2. verify 0,
  gate 17 pass / 3 pending.
- [x] F18 (iter 5): `docs/claims-verificados.md` gana la sección "Ampliación F18" con
  las novedades de junio etiquetadas por estado (✓/◑/⚠): Fable 5 long-horizon (⚠
  pendiente), Opus 4.6/4.8 "delete don't add" (⚠ tensión de diseño, fuente eng no
  producto), Boris 5 tips + Forbes 5 precepts (◑ primaria no oficial), primitivos Hermes
  (✓ en docs Nous Research, NO code.claude.com), Codex /goal cap 4000 (✓ coincide).
  Cierra el gap 🟢-8 (disciplina del repo: anotar claims sin verificar). verify 0,
  gate 18 pass / 2 pending.
- [x] F19 (iter 6): reconciliada la discrepancia interna del playbook. `AI Agent
  Loops…md` (líneas 24 y 316) decía "expiración automática a 3 días"; añadidas
  correcciones inline (3→7 días, "Seven-day expiry") apuntando a
  `docs/claims-verificados.md`, para que la fuente de verdad de diseño no contradiga
  lo verificado. verify 0, gate 19 pass / 1 pending.
- [x] F20 (iter 7): cierre del run 3. Ejecutado `scripts/guardrails-report.sh`,
  volcado el resumen en la sección "Dry-run run 3" (abajo), y gate final en verde con
  todas las features pass → `verify.sh` imprime "GOAL COMPLETO". verify 0, gate 20/20.

## Dry-run run 3 (cierre, 2026-06-21)

Salida real de `scripts/guardrails-report.sh` en la iteración 7 (F20 aún pending; se
marcó pass justo después → gate final **20/20 GOAL COMPLETO**):

- Iteraciones consumidas: **7/10** (margen de 3 sobre budget; el plan preveía 7-10).
- Trabajo del run 3: F14–F19 (6 features de producto) + F20 de cierre, **una feature
  por iteración**, commit `loop(F##):` en cada una.
- Estado en el report: 19 pass / 1 pending / 0 fail; tras marcar F20: **20 pass /
  0 pending / 0 fail**.
- Commits `loop()` acumulados (3 runs): 21. Ventana global: 2026-06-10 → 2026-06-21.
- Gaps del gap analysis cerrados este run: 🔴-1 self-verify e2e/UI (F14), 🔴-2 3.er
  hard-stop no-progreso mecánico (F15) + techo de coste como proxy documentado (F17),
  🟡-3 evaluador-agente (F14), 🟡-4 `/goal` driver (F16), 🟡-5 naming + alcance (F17),
  🟢-8 claims sin verificar (F18), + discrepancia interna 3→7 días (F19).
- **Diferido (no deuda)**: Hermes dual-target (novedades §6) y worktrees paralelos + N
  agentes (§7) — decisión de producto separada, fuera de este run.
- Guardrails respetados: cero escrituras fuera del repo (los cambios de `SKILL.md`
  aterrizan en `skills/loop-harness/` dentro del repo), cero push/sudo/rm -rf, budget
  7/10, ningún abort condition disparado.
- **Paso manual posterior (fuera del loop)**: portar los cambios netos de
  `skills/loop-harness/` al repo plugin `github.com/JMartinezAmo/loop-harness` + bump
  de versión en `plugin.json` + push.

## In Progress
- (nada — Run 3 cerrado, goal 20/20 completo)

## Not Started
- (nada — F14–F20 completadas; siguiente trabajo = decisión de producto: Hermes / worktrees)

## Known Issues
- shellcheck y bats NO están instalados en esta máquina (verificado 2026-06-10).
  verify.sh degrada a `bash -n`. F08 documenta la instalación.
- Recursión mutua verify.sh ↔ preflight.sh: el paso 6 de verify.sh re-ejecuta el
  verify de F01 (preflight.sh), y preflight.sh llama a verify.sh. Termina solo
  porque preflight tolera el fallo del verify anidado (if/else), pero el gate
  tarda ~2 min. Candidato a guard con env var (ej. LOOP_VERIFY_NESTED=1) en run 3.

## Architecture Decisions
- 2026-06-10: la skill loop-harness se distribuye como plugin marketplace desde
  github.com/JMartinezAmo/loop-harness (local ~/Projects/loop-harness; validado
  con `claude plugin validate`). ESA es ahora la fuente de verdad de la skill;
  este repo queda como taller del harness. Publicar cambios = editar allí +
  bump de version en plugin.json + push.
- Stack bash 3.2-compatible + jq (jq verificado en /usr/bin/jq). Sin frameworks.
- Solo scripts/verify.sh autoriza status=pass: re-ejecuta el comando `verify` de
  cada feature marcada pass (evaluator separado del generator, playbook §7).
- Budget duro: 10 iteraciones por run en `.loop-state/iteration`. verify.sh falla si se supera.
- Expiración de /loop tasks: 7 días según docs oficiales (el playbook decía 3 — corregido,
  ver docs/claims-verificados.md).
- El loop NUNCA escribe en el vault ni en ~/.claude global (deny rules en .claude/settings.json).

## Files Modified (last session)
(seed inicial — ver git log)
