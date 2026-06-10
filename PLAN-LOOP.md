# PLAN-LOOP — Run 1: el loop construye el harness

## Goal (verificable)

`scripts/verify.sh` exit 0 con **todas** las features de `feature-list.json` en
`status: "pass"` (F01–F12). El gate re-ejecuta el `verify` de cada feature pass:
no hay forma de declarar el goal completo sin evidencia ejecutable.

## Budget y checkpoints

- **Máx 10 iteraciones** por run. Contador en `.loop-state/iteration` (lo gestiona
  el propio loop según `.claude/loop.md`; verify.sh falla si se supera).
- **Una feature por iteración**, commit obligatorio: `loop(F##): <descripción>`.
- 12 features y 10 iteraciones es deliberado: si el run no completa el goal, se
  revisa `claude-progress.md`, se resetea el contador (`echo 0 > .loop-state/iteration`)
  y se lanza un segundo run. Contexto fresco por run > un run eterno (playbook §6).

## Abort conditions (paran el loop, no se negocian)

1. Iteración > 10.
2. La misma feature falla su verify en 2 iteraciones → status `fail` + revisión humana.
3. Cualquier necesidad de escribir fuera del repo (vault, `~/.claude` global).
4. Necesidad de `git push`, `sudo`, `rm -rf` o dependencias nuevas no justificadas.

## Modo de ejecución

**Recomendado — `/loop` self-paced en sesión interactiva:** hereda los permisos de
la sesión y los deny rules de `.claude/settings.json`; se para con `Esc`; la task
expira sola a los 7 días (verificado en docs oficiales). Bare `/loop` usa
`.claude/loop.md` automáticamente.

**Opción B — headless:** `scripts/loop-local.sh` (Ralph acotado, cap duro 10
iteraciones, log en `loop.log`, checkpoint commit por iteración). Para runs
desatendidos cortos; mismo loop.md, mismos guardrails.

## Prompt de arranque (sesión fresca en esta carpeta)

```
Lee CLAUDE.md, PLAN-LOOP.md y claude-progress.md. Ejecuta scripts/verify.sh y
confírmame en 3 líneas el estado base (features pass/pending, iteración actual).
Si está verde, lanza el loop con:

/loop

(bare /loop usa .claude/loop.md). Respeta el budget de 10 iteraciones y las
abort conditions de PLAN-LOOP.md. Al terminar el run, pega el resumen de
scripts/guardrails-report.sh si existe, o un resumen manual de git log.
```

## Qué mirar al volver

1. `scripts/verify.sh` — ¿verde? ¿goal completo?
2. `git log --oneline` — un commit por feature, mensajes `loop(F##): …`.
3. `claude-progress.md` — decisiones y bloqueos anotados.
4. `.loop-state/iteration` — cuántas iteraciones consumió.
