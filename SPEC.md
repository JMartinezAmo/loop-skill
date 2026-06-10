# SPEC — Harness reutilizable de loops de coding

## Visión

Este repo produce un **harness reutilizable** para correr loops de coding fiables
con Claude Code, destilando los patrones confirmados ([✓]) del playbook
`AI Agent Loops de Coding en 2026….md`:

- **File-based state**: `claude-progress.md` + `feature-list.json` como memoria cross-sesión.
- **Git-as-checkpoint**: un commit por iteración, obligatorio.
- **Goal verificable**: `scripts/verify.sh` es el único árbitro de "done".
- **Guardrails económicos**: budget de iteraciones con enforcement, no solo documentación.
- **Evaluator separado del generator**: verify.sh re-ejecuta los checks de las features
  marcadas `pass` — un agente no puede auto-aprobarse sin evidencia.

## Qué contiene el harness terminado

1. `scripts/` — preflight (ritual de arranque), verify (gate), loop-local (ralph acotado), guardrails-report (audit trail).
2. `templates/` — PROMPT, claude-progress, feature-list, loop.md listos para copiar a cualquier proyecto.
3. `skills/loop-harness/SKILL.md` — skill empaquetable (formato agentskills.io) que bootstrapea el harness en cualquier repo. Destino final: el vault (`~/Projects/claude-code-vault/skills/`), copiado a mano, nunca escrito por el loop.
4. `docs/claims-verificados.md` — mapping claim del playbook → estado verificado en docs oficiales.
5. `README.md` — cómo usarlo: `/loop` interactivo (recomendado), `loop-local.sh` headless, Desktop scheduled tasks.
6. `tests/` — tests bats de los scripts.

## Definición de done

- Todas las features de `feature-list.json` con `status: "pass"`.
- `scripts/verify.sh` exit 0.
- Cada feature tiene su commit con el id en el mensaje.

## No-goals

- No frameworks (LangGraph, etc.): bash + jq + markdown, según el patrón minimal del playbook.
- No autonomía multi-día: budget duro de 10 iteraciones por run.
- No tocar nada fuera de este repo (en particular `~/.claude` global y el vault).
