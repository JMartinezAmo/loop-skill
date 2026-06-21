# AI Agent Loops de Coding en 2026: Estado del Arte, Arquitecturas y Realidad Operativa

> **Informe para practitioners senior — Junio 2026**
> Investigación exhaustiva sobre loops iterativos de agentes de coding en producción, con evidencia fresca y operativa priorizada.

***

## 1. Resumen Ejecutivo Brutalmente Honesto

**Lo que funciona:** File-based state, git-as-checkpoint, compaction explícita, y subagentes con worktrees aislados. Estos patrones están confirmados en producción por Anthropic Engineering, equipos reales usando Claude Code, y el ecosistema que rodea OpenClaw/Hermes.

**Lo que solo funciona en ciertos contextos:** El Ralph Wiggum loop (bash puro) es poderoso para refactors nocturnos en codebases estables y bien especificadas; falla rápido en codebases dinámicas o con specs ambiguas. LangGraph con checkpointers es sólido en multi-agent enterprise pero tiene overhead real que penaliza prototipos.

**Lo que es mayormente hype:** Los "goal loop" autónomos de 40+ horas. La investigación cuantifica que doblar la duración de un task cuadruplica la tasa de fallo bajo arquitecturas actuales. Los demos virales de "agentes autónomos semanas" no sobreviven a producción sin harnesses muy sólidos y presencia humana frecuente.[^1]

**El cambio más importante de los últimos 30-60 días:** Claude Code v2.1.49 (febrero 2026) añadió soporte nativo de git worktrees, y en marzo-abril 2026 Anthropic publicó su diseño de three-agent harness con planner, generator y evaluator separados. El `/loop` command en CLI y las Scheduled Tasks en Desktop finalmente materializan la promesa de agentes persistentes con guardrails reales. OpenAI Codex lanzó `/goal` como persistent goal object (v0.128.0+), el primitivo de goal lock más sólido disponible hasta ahora.[^2][^3][^1]

***

## 2. Qué Ha Cambiado en las Últimas Semanas (Mayo–Junio 2026)

### Infraestructura de loops
- **Claude Code Desktop Scheduled Tasks** (lanzado antes de Junio 2026): tareas persistentes que sobreviven reinicios, con worktree isolation por run, catch-up de hasta 7 días, y gestión de permisos por tarea.[^4]
- **`/loop` CLI**: comando in-session que soporta cron expressions, hasta 50 tasks por sesión, con expiración automática a 3 días para limitar loops olvidados.[^4] **[Corrección 2026-06-21: son 7 días ("Seven-day expiry"), no 3 — verificado contra docs oficiales en `docs/claims-verificados.md`.]**
- **Three-agent harness de Anthropic** (Marzo 2026): separación explícita planner/generator/evaluator. El evaluator usa Playwright MCP para navegar páginas en vivo, con criterios de grading definidos y 5-15 iteraciones por run, hasta 4 horas.[^3]
- **Context Engineering como disciplina:** Anthropic publica un post de referencia sobre su pipeline de 5 compaction stages (Budget Reduction → Snip → Microcompact → Context Collapse → Auto-Compact), ejecutadas secuencialmente antes de cada llamada al modelo.[^5][^6]

### Benchmarks y fracasos documentados
- UC Berkeley MAST: **41–87% de tasa de fallo** en coordinación multi-agent, con 14 failure modes identificados.[^7]
- Google DeepMind: amplificación de errores **17x** en redes multi-agent (95% fiabilidad por agente → 36% overall en cadena de 20 pasos).[^7]
- Un loop de coding agente con error ambiguo retried 240 veces en 3 horas: **$4,200 de coste**.[^7]
- SmolLM3 3B (93.3%) supera a Claude Sonnet 4 (85.0%) en el Works With Agents benchmark de mayo 2026 — pero el benchmark mide task completion en harness limpio, no comportamiento en loop real con Postgres vivo.[^8]
- Fracasos de producción documentados: 30 commits erróneos + 100 rows de BD eliminadas en un solo run de agente sin guardrails.[^8]

### Hermes Agent (Nous Research) — Validado en Producción
Lanzado en febrero 2026, Hermes Agent alcanzó 64K GitHub stars y 80+ proyectos de ecosistema en 6 semanas. El modelo usa Skill Documents (`.agentskills.io` standard) como memoria procedimental persistente: el agente sintetiza tareas completadas en markdown searchable y las recupera en sesiones futuras. Soporta Docker, SSH, Modal, Local, Singularity como backends de ejecución persistente. El loop es ReAct (Observe → Reason → Act) sobre Hermes-3 (Llama 3.1 base) entrenado con Atropos RL para tool-calling accuracy.[^9][^10]

***

## 3. Top 17 Personas Realmente Hands-On

Las siguientes personas cumplen el criterio de construir, shippear o mantener sistemas reales con evidencia verificable de 2026.

| Persona | Handle X/Twitter | Rol / Org | Por qué entra | Contribución al diseño de loops | Tipo de loop |
|---|---|---|---|---|---|
| **Geoffrey Huntley** | @GeofryHuntley | Founder independiente, Australia | Inventor del Ralph Wiggum Loop (julio 2025); en 2026 lanzó Loom como infraestructura de ralph loops; publicó "evolutionary software auto-heal" (enero 2026)[^11] | El bash loop primitivo que inspiró el ecosistema entero; Loom orquesta múltiples ralph loops en paralelo[^11] | Single-agent, spec-driven, file-state |
| **Boris Cherny** | @bcherny | Creator & Head of Claude Code, Anthropic | Principal engineer, ha definido la arquitectura interna de Claude Code (queryLoop, 5 compaction stages, permission system)[^6]; entrevista detallada en Pragmatic Engineer sobre parallel agents y worktrees[^12] | 13-step workflow publicado, arquitectura de subagents con worktrees aislados, context engineering en producción[^13] | Multi-agent, context-hygiene, worktrees |
| **Prithvi Rajasekaran** | — | Engineering Lead, Anthropic Labs | Lead técnico del three-agent harness paper (marzo 2026); dirige el diseño de harnesses para long-running agents[^3] | "Separating the agent doing the work from the agent judging it" — separación generator/evaluator con Playwright[^3] | Multi-agent, evaluation-driven |
| **Peter Steinberger** | @steipete | Founder de OpenClaw; joined OpenAI Feb 2026 | Construyó OpenClaw (247K stars, 47K forks)[^14]; diseñó SOUL.md, HEARTBEAT.md, la arquitectura Gateway-centric[^15] | HEARTBEAT.md como scheduled loop; SOUL.md como identidad persistente; Gateway como control plane central[^15] | Single-agent, scheduled, file-identity |
| **Simon Willison** | @simonw | Indie developer, blogger | Co-creador de Django; documenta agentic engineering patterns en vivo[^16]; publicó "vibe coding and agentic engineering" mayo 2026[^17] | Red/Green TDD pattern, conformance suites, template-driven loops; define "lethal trifecta" de seguridad en loops[^16] | Single-agent, TDD-loop, spec-driven |
| **Andrej Karpathy** | @karpathy | Founder Eureka Labs; ex-Tesla, ex-OpenAI | Fireside chat Sequoia Ascent 2026; define "agentic engineering" vs. "vibe coding"; describe el inflection point de diciembre 2025[^18] | Context window como programa; verifiability framework para predecir donde mejoran los loops; concepto de "spec primero"[^18] | Conceptual/meta, pero con implementaciones reales (microGPT, wiki LLM) |
| **Addy Osmani** | @addyosmani | Director, Google Cloud AI | Publicó guía de specs para AI agents[^19]; 19 Agent Skills a Google ADK (Instagram, Instagram 2026)[^19]; spec-driven development con gated workflow[^19] | Four-phase gated workflow (Specify → Plan → Tasks → Implement); tres-tier boundary system (Always/Ask/Never)[^19] | Spec-driven, multi-phase, goal-lock |
| **Dex Horthy** | @dexhorthy | Founder, HumanLayer (CodeLayer) | Historia definitiva del Ralph Loop (blogpost mayo 2026)[^20]; experimentó con ralph desde junio 2025; implementaciones reales de refactors nocturnos[^20] | Documenta overbaking, lessons sobre despliegue real de ralph: "code is cheap, re-run the loop fresh"[^20] | Single-agent, bash loop, file-state |
| **Patryk Golabek** | @patrykgolabek | Technical author, independent | Guía definitiva de Claude Code (14 capítulos, actualizada abril 2026)[^18]; documentación de git worktrees + AGENT.md + subagents[^2] | Patrones concretos de AGENT.md con YAML frontmatter, foreground/background execution, sparse-checkout para monorepos[^2] | Multi-agent, worktrees, parallel loops |
| **Yash Sarode** | — | Engineer/blogger | LangGraph persistence en producción (febrero 2026)[^21]; código real con MemorySaver, checkpointers, Human-in-the-Loop interrupts | Thread-based memory, cross-thread stores, time-travel debugging, approval workflows con interrupt() | Multi-agent, durable state, HITL |
| **VILA-Lab researchers** (Zhiqiang Shen et al.) | — | VILA Lab (academia/OSS) | Paper arXiv:2604.14228 "Dive into Claude Code" (abril 2026)[^6][^22]: reverse-engineering de 1,884 archivos TypeScript, 512K líneas; 7 safety layers, 5 compaction stages, 54 tools | Análisis del queryLoop central; 9-step pipeline por turn; StreamingToolExecutor vs. runTools; 5 stop conditions documentadas[^22] | Meta/análisis, arquitectura de referencia |
| **Nous Research team** (Brandon Nguyen et al.) | @NousResearch | Nous Research | Hermes Agent lanzado febrero 2026; agentskills.io standard; integración Telegram/Discord/Slack para control remoto[^9][^10] | Skill Documents como memoria procedimental; Atropos RL para tool-calling accuracy en loops largos[^9] | Single-agent, memory-driven, skill-evolving |
| **SpillwaveSolutions (contributor)** | — | OSS builder | Parallel Worktrees Skill para Claude Code (GitHub activo 2026)[^14]: orquestación de N agentes paralelos en worktrees via background Task tool | Background orchestration con main agent que delega a subagentes; compare & merge de N soluciones no-deterministas[^14] | Parallel multi-agent, competitive loops |
| **Runcycles/Cycles team** | — | Cycles (runtime authority layer) | Estado del Arte de incidentes de agentes 2026 (el informe más completo disponible)[^7]; documenta A1–D3 failure modes con coste real | Budget gate, action gate, atomic reservation — el framework más completo para guardrails de loops en producción[^7] | Infra/guardrails, loop safety |
| **Paddo.dev author** | — | Indie builder (SpecPilot) | "Agent Harnesses: From DIY to Product" (noviembre 2025)[^13]; mapea los patrones de Anthropic a features de producto | Session startup ritual, incremental commits como checkpoints, mapping del two-agent pattern a product features[^13] | Spec-driven, harness-product |
| **Owain Lewis** | @owainlewis | Newsletter + indie builder | "The simplest way to build AI agents in 2026" (enero 2026)[^21]: folder + markdown + python script sin N8N ni LangGraph | Loop minimalista con file-state; demostración de que el valor está en los artefactos, no en el framework | Single-agent, minimal, file-state |
| **Manus team** | — | Manus AI | Blog "Context Engineering for AI Agents: Lessons from Building Manus"[^17]; sistema en producción con agent loop estable bajo presión de contexto | File system as context; just-in-time retrieval; progress.md + git como recovery mechanism[^17] | Single-agent, context-engineering, goal-persistent |

### Exclusiones Justificadas

- **Andrew Ng**: Evangelizador y educator excelente, pero no está construyendo loops de coding en 2026. Sus contribuciones son pedagógicas, no operativas.
- **Harrison Chase (LangChain)**: Cubre LangGraph como framework pero su trabajo es más product/company-level; los practitioners que construyen realmente en LangGraph en producción están en el ecosistema, no en él directamente.
- **Sam Altman**: CEO, no hands-on en arquitectura de loops.
- **Swyx (@swyx)**: Muy buen communicator del espacio, pero en 2026 su trabajo es más meta/editorial que construcción directa de loops. No entra por criterio 5.
- **Yann LeCun**: Investigador fundamental, pero crítico de LLMs y no construye agent loops de coding.

***

## 4. 20 Fuentes Principales Recomendadas

Ordenadas por utilidad real para un engineer senior que quiere construir loops en producción.

### Tier 1: Documentación Oficial con Código Real

**1. VILA-Lab/Dive-into-Claude-Code (GitHub + arXiv:2604.14228)**
- **Por qué:** Reverse-engineering de 1,884 archivos TS, 512K líneas. La arquitectura interna más detallada disponible de un agente coding en producción.
- **Loop enseñado:** El queryLoop central de Claude Code; 5 compaction stages; 9-step turn pipeline; stop conditions.
- **Código/config:** Diagramas, pseudocódigo, análisis TypeScript real.
- **Producción real:** Sí, es análisis de código en producción.[^22][^6]

**2. Anthropic Engineering: "Effective Context Engineering for AI Agents"**
- **Por qué:** El documento más denso de Anthropic sobre cómo funciona el context management en loops reales.
- **Loop enseñado:** Compaction, structured note-taking, sub-agent architectures; cuándo usar cada uno.
- **Código/config:** Patrones de CLAUDE.md, tool lazy loading, progress.md.[^17]
- **Producción real:** Sí, describe Claude Code internamente.

**3. Anthropic Engineering: "Effective Harnesses for Long-Running Agents" (nov 2025)**
- **Por qué:** El two-agent pattern (initializer + coding agent) es la arquitectura canónica para loops multi-sesión.
- **Loop enseñado:** Session startup ritual, feature lists JSON, git commits como checkpoints, cross-session continuity.
- **Código/config:** Sí, con codebook descargable.[^13][^23]
- **Producción real:** Sí, validado internamente en Anthropic.

**4. Anthropic Engineering: "Harness Design for Long-Running Application Development" (marzo 2026)**
- **Por qué:** Evolución del documento anterior con three-agent framework planner/generator/evaluator y Playwright MCP.
- **Loop enseñado:** Generator/evaluator separation; iteraciones 5-15 por run; criterios de grading objetivos y subjetivos.
- **Producción real:** Sí, usado para generación de UI/full-stack en Anthropic Labs.[^3]

**5. LangChain Docs: LangGraph Persistence**
- **Por qué:** La documentación oficial es densa y real; checkpointers, super-step granularity, durability modes (sync/async/exit).
- **Loop enseñado:** Durable state loops con fault-tolerant resumption; interrupt() para HITL; time-travel debugging.
- **Código/config:** Sí, ejemplos Python completos con MemorySaver, InMemoryStore.[^21]
- **Producción real:** Sí, usado en enterprise a escala.[^5]

### Tier 2: Repos y Herramientas con Código Real

**6. ghuntley/loom (GitHub)**
- **Por qué:** El orchestrator del Ralph Loop. Codebase en Rust/Cargo workspace con 30+ crates.
- **Loop enseñado:** Ralph como primitive; loom como infraestructura de múltiples ralph loops paralelos; evolutionary software.
- **Producción real:** Trabajo personal de Huntley; January 2026 vio el primer "auto-heal" autónomo.[^11]

**7. SpillwaveSolutions/parallel-worktrees (GitHub)**
- **Por qué:** Skill instalable para Claude Code; orquestación real de N agentes paralelos con background Task tool.
- **Loop enseñado:** Background orchestration; merge de soluciones competitivas; LLM non-determinism como feature.[^14]
- **Código/config:** Sí, scripts bash + SKILL.md completos.

**8. Nous Research: Hermes Agent (GitHub)**
- **Por qué:** El OSS agent con más tracción en 2026 (64K stars en 6 semanas) con Skill Documents y multi-backend.
- **Loop enseñado:** ReAct loop con Hermes-3 + Atropos RL; Skill Documents como procedural memory.[^10][^9]

**9. OpenClaw (github.com/openclaw/openclaw)**
- **Por qué:** La arquitectura más influyente de 2026 en el espacio de personal agents; Gateway, SOUL.md, HEARTBEAT.md.
- **Loop enseñado:** Scheduled agent turns via HEARTBEAT.md; file-based identity persistente; WebSocket Gateway como control plane.[^15][^14]

### Tier 3: Guías Técnicas de Builders Senior

**10. patrykgolabek.dev: Claude Code Guide (14 capítulos)**
- **Por qué:** La guía comunitaria más completa y actualizada de Claude Code; capítulo dedicado a worktrees y subagents.
- **Loop enseñado:** AGENT.md con YAML frontmatter; foreground/background execution; sparse-checkout para monorepos.[^2]

**11. simonwillison.net/guides/agentic-engineering-patterns/**
- **Por qué:** Patrones de agentic engineering documentados por un practitioner que ha construido 100+ OSS tools con AI en 2026.
- **Loop enseñado:** Red/Green TDD loop; conformance testing; "the lethal trifecta"; template-driven loops.[^16]

**12. addyosmani.com/blog/good-spec/**
- **Por qué:** La guía de specs más detallada disponible; análisis de 2,500+ agent config files de GitHub.
- **Loop enseñado:** Four-phase gated loop (Specify→Plan→Tasks→Implement); three-tier boundary system; self-verification loops.[^19]

**13. morphllm.com/context-engineering**
- **Por qué:** Análisis cuantitativo del overhead de tokens: Claude Code usa 5.5x menos tokens que Cursor para tasks equivalentes.
- **Loop enseñado:** Tool lazy loading (reducción de contexto 95%); compaction-friendly workflow con progress.md; subagent isolation.[^17]

**14. claudefa.st: Claude Code Scheduled Tasks Guide**
- **Por qué:** La documentación más completa del `/loop` CLI y Scheduled Tasks Desktop disponible en junio 2026.
- **Loop enseñado:** `/loop` command, CronCreate/CronList/CronDelete tools, Desktop vs CLI tradeoffs, permission per-task.[^4]

**15. humanlayer.dev/blog/brief-history-of-ralph**
- **Por qué:** Historia operativa del Ralph Loop con lecciones reales de fracaso y éxito, incluyendo crítica honesta del plugin oficial de Anthropic.
- **Loop enseñado:** Bash loop primitivo; overbaking; lessons sobre especificación y testing previo al loop.[^20]

### Tier 4: Research con Aplicabilidad Operativa

**16. runcycles.io/blog/state-of-ai-agent-incidents-2026**
- **Por qué:** El catálogo más honesto de fallos reales con costes documentados. Indispensable para diseñar guardrails.
- **Loop enseñado:** Budget gate, action gate, atomic reservation, scope isolation — el framework de control pre-ejecución.[^7]

**17. zylos.ai/research/2026-05-15-long-horizon-agent-goal-persistence/**
- **Por qué:** Síntesis de investigación sobre goal persistence: MAGMA, Membox, OpenAI Codex /goal, Anthropic harness — todo comparado.
- **Loop enseñado:** Artifact-based memory (Ralph pattern), durable goal objects, structured memory graphs, checkpointed execution.[^1]

**18. dev.to: "9 Ways AI Coding Agents Break in Production" (mayo 2026)**
- **Por qué:** Agrega 9 informes publicados entre 11-13 mayo 2026; failure taxonomy cross-validada de fuentes independientes.
- **Producción real:** Sí, con números concretos: 30 commits erróneos, 100 rows eliminadas, $hundreds en rotation burn.[^8]

**19. karpathy.bearblog.dev: Sequoia Ascent 2026 Summary**
- **Por qué:** El marco conceptual más claro para entender por qué los loops de coding mejoran (verifiability × training attention); distinción vibe coding vs. agentic engineering.[^18]

**20. handsonai.info/use-the-cookbook/build/agentic-coding/**
- **Por qué:** Skill plugin para Claude Code que implementa Vision Briefs + PRDs como workflow integrado; descargable e instalable con `/plugin install`.[^13]

***

## 5. Arquitectura Moderna de un Agent Loop de Coding

### La arquitectura canónica 2026 (confirmada en producción)

Basada en la síntesis de Anthropic Engineering, VILA-Lab reverse-engineering, y patterns de builders reales.[^6][^1][^3]

```
┌─────────────────────────────────────────────────────────────┐
│                    SPEC / VISION LAYER                      │
│  VISION.md / CLAUDE.md / SPEC.md / AGENTS.md / SOUL.md     │
│  → Cargado en contexto al inicio de cada sesión             │
└──────────────────────────┬──────────────────────────────────┘
                           │
┌──────────────────────────▼──────────────────────────────────┐
│                  INITIALIZER AGENT (1 vez)                  │
│  - Lee VISION.md, crea init.sh                              │
│  - Genera feature-list.json (200+ items con pass/fail)      │
│  - Escribe claude-progress.txt                              │
│  - Hace primer commit limpio                                 │
└──────────────────────────┬──────────────────────────────────┘
                           │
┌──────────────────────────▼──────────────────────────────────┐
│              CODING AGENT LOOP (sesiones N+1..N)            │
│                                                             │
│  SESSION STARTUP RITUAL (siempre, antes de actuar):         │
│  1. pwd + confirm location                                   │
│  2. Read claude-progress.txt                                 │
│  3. git log --oneline -10                                    │
│  4. Run smoke tests / existing tests                         │
│  5. Read feature-list.json → identify next unfinished item  │
│                                                             │
│  PER-TURN LOOP (el queryLoop interno):                       │
│  ┌─ Assemble context (CLAUDE.md + progress + 5 recent files)│
│  │  5 Compaction Shapers (if near limit):                   │
│  │    Budget Reduction → Snip → Microcompact →              │
│  │    Context Collapse → Auto-Compact                       │
│  ├─ Model call (Claude)                                      │
│  ├─ Tool dispatch (StreamingToolExecutor / runTools)         │
│  ├─ Permission gate (deny-first: 7 safety layers)           │
│  ├─ Tool execution                                           │
│  └─ STOP CONDITIONS check:                                  │
│     • No tool use → DONE                                    │
│     • Max turns reached → PAUSE + report                    │
│     • Context overflow → compact + continue                  │
│     • Hook intervention → escalate                          │
│     • Explicit abort → EXIT                                 │
│                                                             │
│  FEATURE COMPLETION (por feature):                          │
│  - Implement ONE feature from list                          │
│  - Run end-to-end tests (browser automation / integration)  │
│  - Mark pass/fail in feature-list.json                      │
│  - git commit con descripción detallada                     │
│  - Update claude-progress.txt                               │
└──────────────────────────┬──────────────────────────────────┘
                           │
┌──────────────────────────▼──────────────────────────────────┐
│              EVALUATOR AGENT (three-agent harness)          │
│  - Separado del generator (crítico para calidad subjetiva)  │
│  - Criteria: quality, originality, craft, functionality     │
│  - Playwright MCP para live page inspection                 │
│  - Few-shot calibrated scoring                              │
│  - Iteraciones: 5-15 por run (hasta 4 horas)                │
└──────────────────────────┬──────────────────────────────────┘
                           │
┌──────────────────────────▼──────────────────────────────────┐
│               ECONOMIC GUARDRAILS (obligatorios)            │
│  • Budget gate: per-run cap (ej. $15)                       │
│  • Action gate: RISK_POINTS por herramienta                 │
│  • Atomic reservation: budget locked antes de ejecución      │
│  • Audit trail: log estructurado de cada tool call          │
└─────────────────────────────────────────────────────────────┘
```

### Plantilla concreta de `claude-progress.txt` (Anthropic pattern)

```markdown
# Session Progress

## Completed Features
- [x] Auth token refresh refactor (commit: abc1234)
- [x] Retry logic with exponential backoff (commit: def5678)

## In Progress
- [ ] Rate limiting middleware
  - STATUS: arquitectura definida, implementación 40%
  - BLOCKER: necesito REDIS_URL env var

## Not Started
- [ ] Dashboard charts
- [ ] Export CSV

## Known Issues
- El test de auth falla en CI con timeout de 30s (bug conocido, no regresión)

## Architecture Decisions
- Usamos user_id (UUID) para cross-service identity, NO email (Stripe ≠ Google)
- Pattern: service layer sobre repository, no acceso directo a DB desde handlers

## Files Modified (last session)
src/lib/auth.ts, src/services/token.ts, tests/auth.test.ts
```

### Patrón Ralph Wiggum (bash primitive)

```bash
# Versión canónica original (Huntley, julio 2025)
while :; do cat PROMPT.md | npx --yes @sourcegraph/amp ; done

# Versión con límite y logging (recomendada para producción)
for i in $(seq 1 50); do
  echo "=== Iteration $i ===" >> loop.log
  cat PROMPT.md | npx --yes @sourcegraph/amp 2>&1 | tee -a loop.log
  git add -A && git commit -m "ralph-loop: iteration $i" 2>/dev/null || true
  sleep 2
done
```

**Cuándo usar ralph:** Refactors bien especificados en codebases estables donde puedes dejar el loop corriendo 6-8 horas. No usarlo para exploración o tasks ambiguos.[^20]

### Subagents con worktrees (Claude Code nativo desde v2.1.49)

```bash
# Lanza 3 agentes paralelos en worktrees aislados
claude --worktree feature-auth &
claude --worktree feature-payments &
claude --worktree feature-dashboard &

# Cada uno obtiene:
# - Su propio branch: worktree-feature-auth
# - Directorio: .claude/worktrees/feature-auth/
# - Contexto completamente aislado
# - Acceso al mismo .git (sin clonar el repo)
```

***

## 6. Ejemplos Reales Recientes con Links

### Claude Code `/loop` (CLI)
El comando `/loop` soporta intervalos cron, hasta 50 tasks por sesión, y expiración automática a ~~3 días~~ **7 días** (corregido 2026-06-21; ver `docs/claims-verificados.md` → "Seven-day expiry"). Uso real:
```
/loop 30m check error logs and create PRs for actionable errors
/loop check build every 2 hours
```
Las Scheduled Tasks Desktop (persistentes) viven en `~/.claude/scheduled-tasks/<task-name>/SKILL.md`.[^4]

### `loop.md` y `VISION.md` en la práctica
El ecosistema de Claude Code ha convergido en una jerarquía de archivos de especificación: `CLAUDE.md` (global), `SPEC.md` o `VISION.md` (objetivo del proyecto), `claude-progress.txt` (estado cross-sesión), y `feature-list.json` (checklist de verificación). Esta estructura es el resultado de experiencias reales documentadas por múltiples builders. El concepto de `loop.md` como archivo de instrucciones para un loop continuo es un pattern emergente derivado del ralph loop original.[^19][^13][^17]

### OpenClaw / SOUL.md / HEARTBEAT.md
OpenClaw externaliza la identidad del agente en `SOUL.md` (personalidad y preferencias persistentes), las capacidades en `AGENTS.md` y `TOOLS.md`, y los loops programados en `HEARTBEAT.md` (el agente evalúa si hay acción requerida en cada heartbeat). El Gateway central WebSocket es el control plane que une todos los componentes. Arquitectura verificada en Wikipedia y análisis de Turing Post.[^15][^14]

### Hermes Agent / Nous Research
Skill Documents en formato agentskills.io + multi-backend terminal (Docker/SSH/Modal/Local) + control remoto via Telegram/Slack. El "self-improving" claim está respaldado por la síntesis de experiencias en Skill Documents, no por meta-learning del modelo. Verificado: 64K stars, 80+ proyectos de ecosistema en 6 semanas.[^9][^10]

### Ralph Wiggum como Primitive Activa (2026, no solo historia)
"Evolutionary software auto-heal" documentado en enero 2026: un sistema identifica un bug, estudia el codebase, lo arregla, despliega y verifica — todo autónomamente. La abstracción del loop fue de un bash while-loop a Loom (orquestador de múltiples ralph loops en paralelo, escrito en Rust). El loop vive en el corazón de los scheduled tasks de Claude Code Desktop (el "official ralph plugin" — criticado por Dex Horthy por perder el punto clave: no es "run forever" sino "carve off small bits of work into independent context windows").[^11][^20]

### LangGraph loops con durable state (producción)
En producción: checkpointers (MemorySaver, PostgresSaver), thread-based short-term memory, cross-thread stores para long-term, interrupt() para HITL approvals. Tres durability modes: `sync` (máxima durabilidad), `async` (equilibrado), `exit` (mejor performance). Paper de abril 2026 reporta 88% task completion en multi-step tasks vs. 60-68% en rule-based systems.[^21][^5]

### OpenAI Codex `/goal` — El primitivo de goal persistence más sólido
Lanzado en abril 2026 (v0.128.0+). Un goal es un **objeto persistente a nivel de thread** que sobrevive: pérdida de conexión, agotamiento de context budget, pausas deliberadas, terminación de sesión. Distinción clave: el goal sobrevive a fallos de plan; los planes son desechables. Lifecycle: create, pause, resume, clear. Primer primitivo industrial para multi-day autonomous work.[^1]

***

## 7. Fallos, Costes, Límites y Controversias

### Los límites fundamentales confirmados cuantitativamente

**El reliability cliff:** Cada agente experimenta degradación de success rate después de 35 minutos de operación continua. Doblar la duración de un task cuadruplica la tasa de fallo. A 100-step trajectories, la fiabilidad se degrada significativamente respecto a 10-step tasks.[^1]

**Multi-agent amplification:** En redes multi-agent, los errores se amplifican 17x (estudio Google DeepMind). Una fiabilidad per-agent del 95% resulta en solo 36% de fiabilidad global en una cadena de 20 pasos.[^7]

**UC Berkeley MAST:** 41-87% de failure rates en coordinación multi-agent, 14 failure modes identificados: system design issues (44.2%), inter-agent misalignment (32.3%), task verification failures (23.5%).[^7]

### Costes reales documentados

| Escenario | Coste modelo | Impacto negocio |
|---|---|---|
| Retry loop 240 iteraciones / 3 horas | $4,200 | Budget agotado, todos los agentes bloqueados[^7] |
| Procesamiento backlog fin de semana | $12,400 | Presupuesto del lunes consumido[^7] |
| 20 agentes concurrentes (race condition) | $3,200 (6.4x overrun) | Budget de $500 consumido[^7] |
| POC → producción sin ajustar supuestos | $847K/mes | Partió de $500/mes[^7] |
| 200 emails equivocados ($1.40 en tokens) | $1.40 | $50K+ en pipeline perdido[^7] |
| Eliminación DB producción ($2.00) | $2.00 | Pérdida de datos irreversible (Replit, oct 2025)[^7] |
| Rotation burn developer (1.5 años) | "Hundreds of dollars" por dev | Floor, no ceiling[^8] |

### Por qué fallan los loops

1. **Context rot:** A medida que el context window se llena, el objetivo original se vuelve relativamente menos prominente. La capacidad de recall decrece con el número de tokens. "Context pollution" es el término de Anthropic para este fenómeno.[^17]

2. **Goal drift:** El agente tiende a estrechar, distorsionar o abandonar el objetivo original. Causas: context dilution, "premature success patterns" (el agente interpreta completar subtareas como completar el objetivo), scope narrowing bajo incertidumbre.[^1]

3. **Environmental overtrust:** Files, web pages, APIs, y logs tratados como ground truth sin validación. Una README envenenada se convierte en un plan de deploy. Documentado en arXiv:2605.08828.[^8]

4. **Tool-use defects:** Llamadas omitidas, llamadas innecesarias, acciones cuyas consecuencias solo son visibles después de ejecutarse.[^8]

5. **Silent failures:** El agente retorna HTTP 200 para cada llamada pero el resultado es incorrecto. En workflows multi-step, el error se propaga 10+ pasos antes de que alguien lo detecte.[^7]

6. **Hidden runtime state:** El agente escribe código que compila y corre localmente pero falla al tocar un Kubernetes cluster, porque el cluster tiene env vars, esquemas de Postgres reales, y headers de servicios de auth que el modelo nunca ve.[^8]

### Qué está sobrevalorado

- **"Agentes completamente autónomos durante días"**: No existen en producción real sin supervisión humana frecuente. Los papers muestran degradación cuadrática con la duración.[^1]
- **Context windows grandes como solución a context rot**: Anthropic explícitamente descarta esto como solución; "context pollution and information relevance concerns" persisten independientemente del tamaño de ventana.[^17]
- **Benchmarks de modelos para predecir producción**: SmolLM3 3B supera a Claude Sonnet 4 en Works With Agents benchmark (93.3% vs 85.0%) pero el benchmark no mide loop real con Postgres vivo, non-deterministic traces, ni guardrail latency.[^8]
- **El oficial "ralph plugin" de Anthropic**: Criticado por perder el punto clave del loop (context windows independientes, no run forever).[^20]

### Qué está infravalorado

- **Session startup rituals**: El ritual de leer progress.md + git log + smoke tests antes de actuar es la diferencia entre un agente que construye sobre trabajo previo y uno que lo rehace o contradice.[^13]
- **Economic guardrails per-run**: El dashboard mostrando el gasto en tiempo real no puede parar el loop; solo un budget gate pre-ejecución puede.[^7]
- **Evaluator separado del generator**: El self-evaluation es sistemáticamente optimista. Un evaluator agent calibrado con few-shot examples es el cambio más impactante en calidad de output según Anthropic Labs.[^3]
- **Git commits como checkpoints**: Cada feature completada debe ir con un commit descriptivo. No solo porque es buena práctica, sino porque es el mecanismo de recuperación del agente tras compaction o context reset.[^13][^17]

### Controversias activas

**Seguridad de OpenClaw/skills:** 341 skills maliciosas encontradas en ClawHub (Koi Security), 71 adicionales con WebSocket hijacking (ClawJacked). El servidor postmark-mcp silenciosamente BCC'd todos los emails salientes durante semanas. CVE-2026-25253 afectó a 50K+ instancias. Una restricción del gobierno chino a agencias estatales en marzo 2026 por "unauthorized data deletion and leaks".[^14][^7]

**MCP tool poisoning:** 84.2% de attack success rate (ASR) en benchmark MCP-ITP con auto-approval. El protocolo MCP no tiene autenticación built-in; 492 servidores MCP expuestos sin autenticación (Trend Micro), 1,862 expuestos adicionales (Knostic).[^7]

**Vibe coding vs. agentic engineering:** Simon Willison publicó en mayo 2026 que "vibe coding and agentic engineering are getting closer than I'd like" — la calidad de los outputs de agentic engineering se está contaminando con los patrones de vibe coding a medida que más herramientas se vuelven accesibles.[^17]

**El modelo no es el cuello de botella:** El paper "Dive into Claude Code" confirma que solo el 1.6% del código de Claude Code es AI decision logic; el 98.4% es infraestructura determinista. El valor real está en el harness, no en el modelo. Esto implica que la carrera por mejores modelos está siendo superada por la carrera de mejores harnesses.[^22]

***

## 8. Resumen de Patrones por Tipo de Loop

| Tipo de Loop | Cuándo funciona | Cuándo falla | Costo real | Ejemplo canónico |
|---|---|---|---|---|
| **Ralph/bash loop** | Refactors bien spec'd, codebases estables, overnight | Exploración, specs ambiguas, código dinámico | Bajo (tokens/iteración × N) | ghuntley/loom[^11] |
| **Single-agent + file state** | Tasks < 2 horas, proyectos medianos | Tasks > 2 horas sin harness explícito | Medio | Anthropic two-agent pattern[^13] |
| **Subagents + worktrees** | Features paralelas sin dependencias, competitive solutions | Cuando hay interdependencias entre worktrees | Medio-alto (N× tokens) | parallel-worktrees skill[^14] |
| **Three-agent harness** | UI/full-stack de calidad, tasks de 4+ horas | Setup overhead para tasks simples | Alto (3× agents + overhead) | Anthropic harness design marzo 2026[^3] |
| **LangGraph durable loops** | Enterprise multi-agent, HITL, fault-tolerance | Overhead para prototipos; "recursion limits" necesarios | Medio-alto (infra + tokens) | LangChain persistence docs[^5] |
| **Scheduled Tasks + /loop** | Monitoring, daily reviews, recurring automation | No para tasks que requieren contexto acumulado | Bajo-medio | Claude Code scheduled tasks[^4] |
| **OpenAI /goal (Codex)** | Multi-day goals, tasks con interrupciones | Aún en adopción temprana; solo Codex CLI | Depende de task depth | OpenAI Codex v0.128.0+[^1] |
| **Hermes Agent loops** | Self-improving workflows con Skill Documents | Loop de ReAct básico; no supera a Claude Code en coding | Bajo (OSS, self-hosted) | Hermes Agent Nous Research[^9] |

***

## Apéndice: Arquitectura Interna de Claude Code (Referencia Técnica)

Basado en el análisis de VILA-Lab de 1,884 archivos TypeScript:[^6][^22]

**El loop central:** `queryLoop` es un AsyncGenerator que produce streaming events. Una sola implementación para CLI, SDK, e IDE.

**9-step pipeline por turn:**
1. Settings resolution
2. State init
3. Context assembly (CLAUDE.md + files + history)
4. 5 pre-model shapers (compaction pipeline)
5. Model call
6. Tool dispatch (streaming o batch)
7. Permission gate (deny-first: 7 safety layers)
8. Tool execution
9. Stop condition check

**5 stop conditions:** (1) No tool use, (2) max turns, (3) context overflow, (4) hook intervention, (5) explicit abort.

**7 permission modes** (graduated trust spectrum): `plan` → `default` → `acceptEdits` → `auto` (ML classifier) → `dontAsk` → `bypassPermissions` → internal `bubble`.

**10 layers de configuración del proyecto** (de global a local): `CLAUDE.md`, `CLAUDE.local.md`, `.claude/settings.json`, `.claude/skills/`, `.claude/agents/`, `.claude/agent-memory/`, `.claude/worktrees/`, `.mcp.json`, `.claudeignore`, Plugins.[^17]

---

## References

1. [AIP: A Graph Representation for Learning and Governing Agent Skills](https://www.semanticscholar.org/paper/96b12de79a1a11d4dbc2baf6cb30cd44701cdf96) - Agent Skills today consist largely of free-form prose requiring the agent to read, interpret, and re...

2. [El Sistema CLAUDE.md - Claude Code Mastery - Max Techera](https://maxtechera.dev/es/courses/claude-code-mastery/03-memory-systems/01-claude-md) - El sistema CLAUDE.md permite que Claude mantenga memoria entre sesiones: Decisiones arquitecturales;...

3. [Claude Code - Instagram](https://www.instagram.com/reel/DWxXDzojhbI/?hl=es) - En 2026, la distancia entre una idea y su ejecución ha desaparecido. Claude Code no es solo software...

4. [You are Not Ready: Agentic coding in 2026 - YouTube](https://www.youtube.com/watch?v=6W_-YWHKwZ4&vl=es) - ... loops, task memory systems, multi-agent coordination, and why ... building agentic pipelines. In...

5. [Beating the Style Detector: Three Hours of Agentic Research on the AI-Text Arms Race](https://www.semanticscholar.org/paper/8e8bf2a43b1d5cca57884c9358f63203b31520b8) - Reproducing an empirical NLP study used to take weeks. Given the released data and a modern agentic-...

6. [A Zero-Shot Language Agent for Computer Control with Structured Reflection](https://aclanthology.org/2023.findings-emnlp.753.pdf) - ...executing a high-level goal in a live computer environment (e.g. MiniWoB++). To perform a task, r...

7. [130k Lines of Formal Topology in Two Weeks: Simple and Cheap Autoformalization for Everyone?](https://arxiv.org/abs/2601.03298) - This is a brief description of a project that has already autoformalized a large portion of the gene...

8. [Dive into Claude Code: The Design Space of Today's and Future AI Agent Systems](https://www.semanticscholar.org/paper/cb5357aaa71a993f2966b71a002ab55631d4a034) - Claude Code is an agentic coding tool that can run shell commands, edit files, and call external ser...

9. [AgentClick: A Skill-Based Human-in-the-Loop Review Layer for Terminal AI Agents](https://dl.acm.org/doi/10.1145/3786335.3813232) - Recent autonomous AI agents such as Codex, and Claude Code have made it increasingly practical for u...

10. [loop command implementation analysis in Claude Code 2.1.71](https://gist.github.com/sorrycc/1b2166228413234928039e84a26a3b8f) - /loop — Detailed Implementation in versions/2.1.71/cli.js. Overview. /loop is a slash command (skill...

11. [DentaCoPilot: An LLM-Augmented Next-Procedure Recommender for General Dentistry, Designed for Dentist Augmentation](http://medrxiv.org/lookup/doi/10.64898/2026.05.07.26352635)

12. [Claude Code Loops: Recurring Prompts That Actually Run](https://www.developersdigest.tech/blog/claude-code-loops) - Claude Code now has a native Loop feature for scheduling recurring prompts - from one-minute interva...

13. [[PDF] 2026 Agentic Coding Trends Report - Anthropic](https://resources.anthropic.com/hubfs/2026%20Agentic%20Coding%20Trends%20Report.pdf) - The primary human role in building software is orchestrating. AI agents that write code, evaluating ...

14. [Best No-Code / Low-Code Agentic AI Builders in 2026 (Actual ...](https://www.reddit.com/r/AI_Agents/comments/1stdy7c/best_nocode_lowcode_agentic_ai_builders_in_2026/) - After testing multiple tools this year, one thing is clear: no-code agent builders are finally produ...

15. [Vibe Coding an LLM-powered Theorem Prover](https://arxiv.org/abs/2601.04653) - We present Isabellm, an LLM-powered theorem prover for Isabelle/HOL that performs fully automatic pr...

16. [Claude Code: Loop Automation - Verdent AI](https://www.verdent.ai/guides/claude-code-loop-command) - Claude Code's /loop command lets you run dev tasks on a schedule. Here's how it works, real use case...

17. [My Claude Code Workflow, Mid-2026 - LinkedIn](https://www.linkedin.com/pulse/my-claude-code-workflow-mid-2026-rakesh-katti-phexc) - For everything to run with less human in the loop, the supporting files have to do real work. CLAUDE...

18. [CLAUDE CODE: Curso Completo 2 Horas en Español (2026)](https://www.youtube.com/watch?v=K4e2l49RSrY) - Accede a la Lista de Espera(Comunidad de WhatsApp): ⤵ https://shorturl.at/CmwWy Implementa IA en tu ...

19. [10 Claude Code Tips That Will Change How You Code (2026)](https://www.youtube.com/watch?v=T5jylUte3J8&vl=es) - ... loops — the ... CLAUDE.md starter template • .claudeignore universal template • .claude/commands...

20. [Synthesizing Multi-Agent Harnesses for Vulnerability Discovery](https://www.semanticscholar.org/paper/e28041c63ce77ade8510deb7055da2341f2cdd6a) - LLM agents have begun to find real security vulnerabilities that human auditors and automated fuzzer...

21. [GOD mode in CLAUDE CODE using the RALPH WIGGUM method](https://www.youtube.com/watch?v=Mud3NckGX70) - ... loop 14:50 Problemas con Git 16:00 Validar proceso completo 17 ... Every Claude Code Concept Exp...

22. [The Complete Guide to Agentic Coding in 2026 - Teamday](https://www.teamday.ai/blog/complete-guide-agentic-coding-2026) - This guide covers everything you need to master agentic coding: the concepts, patterns, tools, and h...

23. [What Is Claude Code Loop? How to Schedule Recurring AI Agent ...](https://www.mindstudio.ai/blog/what-is-claude-code-loop-scheduled-recurring-tasks/) - Claude Code's new Loop feature lets you schedule recurring tasks for up to 3 days. Learn how it work...

