---
name: loop-harness
description: Diseña y monta un harness de loops de coding acotados (feature-list verificable, verify gate, budget de iteraciones, progress file) en el repo actual, y lanza el loop. Usar cuando el usuario diga "ayúdame a preparar el loop", "prepara este repo para un loop", "monta el harness de loops", "quiero que Claude programe solo / en bucle / de forma autónoma", "diseña el loop para esta app", o quiera convertir un backlog en features verificables antes de un run autónomo.
---

# loop-harness — diseño, bootstrap y lanzamiento de loops acotados

Convierte "ponte a programar solo" en un loop seguro: **una feature por
iteración, un comando `verify` cuyo exit 0 es la única forma de marcar pass,
budget duro de iteraciones, y memoria persistente entre iteraciones**. Es
*loop engineering* aplicado: diseñas el loop que promptea al agente (automations
+ skills + state/memory), no prompteas al agente directamente. Cubre un
subconjunto single-agent / single-worktree a propósito; worktrees paralelos y
sub-agents quedan fuera de alcance (ver README → "Loop engineering").

Esta skill es autocontenida: todos los archivos que necesita (`templates/` y
`scripts/`) están en la carpeta de la skill, junto a este SKILL.md — localízalos
ahí, donde sea que esté instalada (`~/.claude/skills/loop-harness/`, la caché
de plugins, etc.). No requiere ningún otro repo.

Trabaja en TRES fases, en orden. No saltes a la fase 2 sin cerrar la 1.

## Fase 1 — Diseño (entrevista al usuario)

Antes de copiar nada, entrevista al usuario hasta tener respuestas concretas a:

1. **Goal del run, verificable**: ¿qué comando demuestra que el run terminó
   bien? (ej. "`npm test` sale 0 y las 8 features están pass"). Si el goal no
   es ejecutable, reformúlalo con el usuario hasta que lo sea.
2. **Backlog → features**: pide la lista de tareas y conviértelas una a una.
   **Regla de oro: si una feature no tiene un comando `verify` automatizable
   (exit 0 = hecha), reescríbela o pártela hasta que lo tenga.** Ejemplos:
   - "hacer el login" → "POST /login con credenciales válidas devuelve 200"
     con `verify: curl -s -o /dev/null -w '%{http_code}' ... | grep -q 200`
   - "que funcione el carrito" → `verify: npm test -- cart.test.js`
   - "mejorar la home" → "la home compila sin errores" con `verify: npm run build`
3. **Stack y comandos del repo**: build, test, lint (se usan en los `verify`).
4. **Budget**: iteraciones máximas por run (default 10; más de 10 requiere
   justificación del usuario).
5. **Abort conditions**: además de las fijas (ver Guardrails), ¿algo más que
   deba parar el loop?
6. **Modo de ejecución**: interactivo (`/loop`, recomendado), headless
   (`scripts/loop-local.sh`) o tarea programada.

### Clasifica el "done" de cada feature → su estrategia de verify

El comando `verify` no es siempre un `grep`/`jq`. En la Fase 1, para cada feature
clasifica qué tipo de "done" tiene y elige su verify en consecuencia. Un verify
que solo comprueba que un archivo existe o compila NO demuestra que la feature
funcione end-to-end (Boris tip 5: *"asegúrate de que Claude tenga forma de
auto-verificarse end-to-end"*).

| Tipo de "done" | Verify recomendado | Ejemplo |
|---|---|---|
| **(a) Objetivo / CLI / estructural** (default) | Comando determinista, exit 0 = hecho. Modo por defecto y, para checks objetivos, el más robusto (inmune al drift de evaluadores-LLM). | `npm test`, `jq -e`, `grep -q`, `bash -n`, `cargo build` |
| **(b) Servicio / runtime / backend** | Un verify que **arranca el servidor entero** y le pega un smoke test e2e. Patrón `init.sh`: levanta el servicio, espera el healthcheck, hace la petición real y lo tumba. | `init.sh` arranca `npm start`, espera health, `curl -fs localhost:3000/health \| grep -q ok`, luego `kill` |
| **(c) UI / visual / subjetivo** | NO un `grep`. El verify debe **navegar la app viva** vía un MCP de navegador (**Playwright** MCP o **Claude in Chrome**), o delegar en un **evaluador**-agente separado con su propio contexto y una **rúbrica** granular (5-15 iteraciones). | Playwright MCP que carga la página y asercia el DOM; o subagente evaluador con rúbrica de diseño |

**Cómo elegirlo en la entrevista**: por cada feature pregunta *"¿el 'done' es
objetivamente checkeable con un comando, o requiere ver la app levantada / juzgar
calidad subjetiva?"*.

- Objetivo → verify determinista (rama **a**, lo normal).
- Runtime → verify tipo `init.sh` que arranca el servidor + smoke e2e (rama **b**;
  el playbook §5 documenta el patrón "init.sh arranca server + e2e").
- UI/subjetivo → MCP de navegador (Playwright / Claude in Chrome) o evaluador-agente
  con rúbrica (rama **c**).

**Dos modos de evaluador, y cuándo cada uno**:

- **Determinista (default)**: el `verify` es un script. Correcto y superior para
  todo lo objetivamente checkeable (tests, lint, build, contratos de API). No
  deriva con los upgrades de modelo.
- **Evaluador-agente (rama opcional)**: un subagente separado del generador, con
  Playwright / Claude in Chrome y una rúbrica, para calidad subjetiva (diseño/UX)
  que un `grep` no puede puntuar. Nunca el mismo agente que escribió el código
  (queda "demasiado amable corrigiendo su propia tarea").

Mantén el determinista como default; añade la rama runtime o la de evaluador-agente
solo cuando el "done" de esa feature lo exige.

Cierra la fase presentando la feature-list propuesta (id, título, verify) y
pidiendo confirmación explícita.

## Fase 2 — Bootstrap del repo

1. Si el repo no tiene git: `git init` + commit inicial.
2. Comprueba dependencias: `bash`, `git`, `jq` (requeridos). Si falta jq,
   indica cómo instalarlo y para.
3. Copia los assets de esta skill a sus destinos y sustituye los
   `<placeholders>` con lo acordado en la Fase 1:

   | Asset de la skill | Destino en el repo |
   |---|---|
   | `templates/loop.template.md` | `.claude/loop.md` |
   | `templates/claude-progress.template.md` | `claude-progress.md` |
   | `templates/feature-list.template.json` | `feature-list.json` (con las features REALES de la entrevista) |
   | `templates/PROMPT.template.md` | `PROMPT.md` (solo si modo headless) |
   | `scripts/verify.template.sh` | `scripts/verify.sh` (`chmod +x`) |
   | `scripts/preflight.template.sh` | `scripts/preflight.sh` (`chmod +x`) |
   | `scripts/loop-local.template.sh` | `scripts/loop-local.sh` (`chmod +x`, solo si modo headless) |
   | `scripts/guardrails-report.template.sh` | `scripts/guardrails-report.sh` (`chmod +x`) |

4. Ajusta `MAX_ITERATIONS` en `scripts/verify.sh` y `.claude/loop.md` al
   budget acordado. Si el proyecto tiene más archivos de estado obligatorios,
   añádelos al paso 1 del gate.
5. Añade (o crea) en el `CLAUDE.md` del repo una sección breve `## Loop
   harness` con: el ritual de arranque (leer progress, `git log -10`,
   `scripts/verify.sh`), una-feature-por-iteración, commit `loop(F##): …` por
   iteración, y que solo `scripts/verify.sh` autoriza `pass`.
6. Crea `.loop-state/` (el contador lo crea la primera iteración).
7. **Cierre obligatorio**: ejecuta `scripts/verify.sh`. Debe salir 0 (verde
   con todas las features pending). Si no, arréglalo antes de seguir.

## Fase 3 — Lanzamiento y vuelta

- **Interactivo (recomendado)**: di al usuario que escriba `/loop` (a secas:
  usa `.claude/loop.md` automáticamente; self-paced; se para con `Esc`; la
  task expira sola a los 7 días).
- **`/goal` como driver alternativo** (cuando el fin es una condición verificable):
  en vez de `/loop` (que itera por tiempo/turnos), `/goal "<condición demostrable en
  el transcript>"` mantiene la sesión trabajando hasta cumplir esa condición. Encaja
  con este harness porque su cierre YA es una condición verificable. Ejemplo:
  `/goal "scripts/verify.sh imprime 'GOAL COMPLETO' con todas las features pass"`.
  **Caveats verificados** (ver `docs/claims-verificados.md` → `/goal`, v2.1.139+):
  el evaluador de `/goal` NO ejecuta tools ni lee ficheros — solo juzga lo que ya
  está en la conversación, así que la salida de `scripts/verify.sh` debe quedar
  impresa en el transcript en cada vuelta; la condición ≤ 4.000 chars; 1 goal por
  sesión. `/goal` sustituye al *driver* del loop, NO al gate: `verify.sh` sigue
  siendo la única autoridad de `pass`.
- **Headless**: `scripts/loop-local.sh [max_iter]` — cap duro, log en
  `loop.log`, checkpoint commit por iteración.
- **Al volver del run**: `scripts/guardrails-report.sh` (resumen), `git log
  --oneline` (un commit por feature) y `claude-progress.md` (decisiones).
- **Si el goal quedó incompleto**: revisar progress, `echo 0 >
  .loop-state/iteration` y lanzar otro run con contexto fresco. Varios runs
  cortos > un run eterno.

## Guardrails que el bootstrap NUNCA relaja

- Budget duro de iteraciones (el gate falla si se supera).
- Solo el gate autoriza `status: "pass"` (evaluator separado del generator).
- Una feature por iteración, commit por iteración (`loop(F##): …`).
- Prohibido escribir fuera del repo destino, `git push`, `sudo`, `rm -rf`.
- La misma feature falla su verify 2 iteraciones → status `fail` + revisión
  humana, el loop para.
- Sin dependencias nuevas no justificadas en el progress file.
