# Claims del playbook verificados contra docs oficiales

Verificación: 2026-06-10, Claude Code v2.1.170, code.claude.com/docs.
Regla: nada del playbook etiquetable [⚠] se usa en el harness sin pasar por esta tabla.

| Claim del playbook | Estado | Fuente oficial |
|---|---|---|
| `/loop` existe, con intervalo fijo y modo self-paced | ✓ Verificado | [docs/en/scheduled-tasks](https://code.claude.com/docs/en/scheduled-tasks) |
| Soporta cron expressions (vía CronCreate, 5 campos) | ✓ Verificado | ídem |
| Máx 50 tasks por sesión | ✓ Verificado | ídem ("A session can hold up to 50 scheduled tasks") |
| Expiración automática a **3 días** | ✗ **INCORRECTO: son 7 días** ("Seven-day expiry") | ídem |
| `loop.md` como "patrón emergente" | ✓ y más: es mecanismo **oficial**. `.claude/loop.md` (proyecto) > `~/.claude/loop.md` (usuario), cap 25.000 bytes | ídem |
| Requiere versión ≥ X | v2.1.72+ para scheduled tasks; local: v2.1.170 ✓ | ídem |
| Desktop tasks en `~/.claude/scheduled-tasks/<task>/SKILL.md` | ✓ Ruta oficial (YAML frontmatter name/description + prompt en el body). No existe en esta máquina porque nunca se creó una task Desktop | [docs/en/desktop-scheduled-tasks](https://code.claude.com/docs/en/desktop-scheduled-tasks) |
| Desktop: catch-up de hasta 7 días, 1 run por task (la más reciente perdida) | ✓ Verificado | ídem |
| Desktop: worktree isolation por run (toggle) y permisos por task | ✓ Verificado | ídem |
| `/goal` es exclusivo de OpenAI Codex | Incompleto: **Claude Code tiene `/goal` propio** (completion condition cross-turn) | [docs/en/goal](https://code.claude.com/docs/en/goal), changelog 2.1.152 |
| Worktrees nativos en Claude Code | ✓ (`--worktree`, `EnterWorktree`, settings `worktree.baseRef`/`worktree.bgIsolation`) — el playbook citaba v2.1.49, settings relevantes aparecen en 2.1.133–2.1.154 | [changelog](https://code.claude.com/docs/en/changelog) |
| Jitter del scheduler | ✓ Documentado: recurrentes hasta +30 min (o medio intervalo); one-shot en :00/:30 hasta 90s antes | docs/en/scheduled-tasks |
| `CLAUDE_CODE_DISABLE_CRON=1` desactiva el scheduler | ✓ Verificado | ídem |

## Ampliación F11 (run 2, 2026-06-10): /goal, Monitor, Routines

Fuentes leídas completas: [docs/en/goal](https://code.claude.com/docs/en/goal),
[docs/en/tools-reference#monitor-tool](https://code.claude.com/docs/en/tools-reference#monitor-tool),
[docs/en/routines](https://code.claude.com/docs/en/routines).

### `/goal` (completion condition cross-turn)

| Claim | Estado | Detalle verificado |
|---|---|---|
| `/goal` mantiene la sesión trabajando hasta cumplir una condición | ✓ Verificado | Tras cada turno, un small fast model (default Haiku) evalúa la condición; "no" → otro turno con la razón como guía; "yes" → goal cleared |
| Es un mecanismo distinto de `/loop` | ✓ Verificado | `/goal` dispara al acabar el turno anterior; `/loop` por intervalo de tiempo; Stop hook con lógica propia. Tabla comparativa oficial en la página |
| Implementación | ✓ Verificado | "wrapper around a session-scoped prompt-based Stop hook". El evaluador NO ejecuta tools ni lee ficheros: solo juzga lo que ya está en la conversación |
| Requisitos/límites | ✓ Verificado | v2.1.139+; 1 goal por sesión; condición ≤ 4.000 chars; requiere trust dialog aceptado; no disponible con `disableAllHooks` |
| Headless | ✓ Verificado | `claude -p "/goal <condición>"` corre el loop hasta completar en una sola invocación |
| Relevancia para el harness | Nota de diseño | `/goal` es alternativa a `/loop` para este harness cuando el fin es una condición verificable ("verify.sh sale 0 y 0 features pending") en vez de un intervalo. La condición debe ser demostrable en el transcript (ej. salida de verify.sh) |

### Monitor tool

| Claim | Estado | Detalle verificado |
|---|---|---|
| Monitor como alternativa a polling | ✓ Verificado | "Runs a command in the background and feeds each output line back to Claude". En `/loop` dinámico, "Monitor... avoids polling altogether and is often more token-efficient and responsive" |
| Requisitos | ✓ Verificado | v2.1.98+; requiere permiso (usa las MISMAS reglas allow/deny de Bash) |
| Limitaciones | ✓ Verificado | No disponible en Bedrock/Vertex/Foundry, ni con `DISABLE_TELEMETRY` o `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`. Los monitor tasks NUNCA se restauran con `--resume` |
| Plugins pueden declarar monitors auto-arrancados | ✓ Verificado | docs/en/plugins-reference#monitors (referenciado desde tools-reference; detalle no leído) |

### Routines (cloud)

| Claim | Estado | Detalle verificado |
|---|---|---|
| Routines = scheduling en cloud Anthropic, sin máquina encendida | ✓ Verificado | "execute on Anthropic-managed cloud infrastructure". **Research preview**: comportamiento y límites pueden cambiar |
| Triggers | ✓ Verificado | 3 tipos combinables: schedule (mín. **1 hora**), API (POST + bearer token por routine, beta header `experimental-cc-routine-2026-04-01`), GitHub events (PR/release) |
| Acceso al repo | ✓ Verificado | Fresh clone por run desde la default branch; push solo a ramas `claude/`-prefixed salvo "Allow unrestricted branch pushes". SIN acceso a ficheros locales |
| Permisos | ✓ Verificado | "no permission-mode picker and no approval prompts during a run" — corre autónomo; el scoping es por repos + environment (network allowlist) + connectors |
| Planes y límites | ✓ Verificado | Pro/Max/Team/Enterprise con Claude Code on the web; cap diario de runs por cuenta (one-offs exentos); consume usage de la suscripción |
| `/schedule` en CLI | ✓ Verificado | Crea/gestiona solo triggers de schedule (API/GitHub solo desde web); requiere login claude.ai (no API key/Bedrock/Vertex) y v2.1.81+ |
| Relevancia para el harness | Nota de diseño | El modo "Desktop scheduled task" del README sigue siendo el indicado para este repo local (Routines no ve ficheros locales). Routines serviría para correr el harness sobre un clon de GitHub |

## Pendiente de verificar (no usar como hecho)

- Three-agent harness de Anthropic (planner/generator/evaluator, Playwright MCP, 5-15
  iteraciones): citado a engineering blog; no verificado en docs de producto. El harness
  adopta solo el principio (evaluator ≠ generator) vía verify.sh.
- Cifras de fallo (MAST 41-87%, amplificación 17x, $4.200/240 retries): fuentes
  secundarias del playbook; se usan como motivación de guardrails, no como datos firmes.
- ~~Monitor tool como alternativa a polling~~: VERIFICADO en F11 (ver tabla Monitor arriba).
- Detalle de plugin monitors (docs/en/plugins-reference#monitors): referenciado pero no leído.
- Claims sobre Hermes/OpenClaw/Loom: fuera del alcance del harness; sin verificar.

## Ampliación F18 (run 3, 2026-06-21): novedades de la investigación de junio

De `docs/novedades-2026-06-21.md` (gap analysis de la investigación de loop engineering
22-may→21-jun). Cada claim con su estado. Regla del repo: nada de esto se usa como hecho
hasta confirmarlo en docs oficiales (code.claude.com / docs.claude.com). Leyenda:
✓ verificado · ◑ fuente primaria no oficial · ⚠ pendiente de verificar.

| Claim nuevo | Estado | Nota |
|---|---|---|
| **Claude Fable 5 idóneo para long-horizon agentic autonomy** (Linas, Substack) | ⚠ Pendiente de verificar | El entorno confirma que Fable 5 existe (model id `claude-fable-5`); la *idoneidad para long-horizon* es claim de fuente secundaria, no verificado en docs oficiales |
| **Opus 4.6/4.8: "older harness patterns should be deleted, not added to"** (Anthropic eng, 18-may/24-mar) | ⚠ Tensión de diseño, no doc de producto | Fuente Anthropic engineering, no doc de producto. Tensión directa con este repo (que añade ceremonia): con Opus 4.8, ¿cuánto scaffolding es reducible? Anotado como pregunta de diseño abierta, NO como mandato |
| **Boris Cherny — 5 tips (8-jun)**, esp. tip 5 "self-verify end-to-end" | ◑ Fuente primaria no oficial | Útil como checklist; citable pero no "doc oficial". El tip 5 motivó F14 |
| **Forbes — 5 precepts (17-jun)** | ◑ Fuente primaria no oficial | Checklist; no doc de producto |
| **Primitivos Hermes**: `cronjob(no_agent=True)` (watchdog cero-tokens), `delegate_task_async` (#5586), `memory` tool cross-session | ✓ Verificado en docs Nous Research, **NO** en code.claude.com | Fuera del alcance del harness Claude-only (novedades §6). Etiquetado explícito: producto Hermes, no Claude Code |
| **Codex `/goal` cap 4.000 chars** | ✓ Coincide con el cap de `/goal` de Claude ya verificado (F11) | Misma cifra; refuerza el caveat de F16 |
