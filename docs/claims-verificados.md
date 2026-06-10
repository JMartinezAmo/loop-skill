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

## Pendiente de verificar (no usar como hecho)

- Three-agent harness de Anthropic (planner/generator/evaluator, Playwright MCP, 5-15
  iteraciones): citado a engineering blog; no verificado en docs de producto. El harness
  adopta solo el principio (evaluator ≠ generator) vía verify.sh.
- Cifras de fallo (MAST 41-87%, amplificación 17x, $4.200/240 retries): fuentes
  secundarias del playbook; se usan como motivación de guardrails, no como datos firmes.
- Monitor tool como alternativa a polling: mencionado en docs de scheduled-tasks;
  detalle en tools-reference pendiente de leer (→ F11).
- Claims sobre Hermes/OpenClaw/Loom: fuera del alcance del harness; sin verificar.
