#!/usr/bin/env bash
# Toolchain dev del harness: detecta qué hay instalado y qué falta.
# NO instala nada por sí solo — imprime el comando para que lo ejecute el humano.
# Sin shellcheck, verify.sh degrada a `bash -n`; sin bats, F09 no puede correr tests.
set -euo pipefail

MISSING=0

check() {
  # $1 = binario, $2 = paquete brew, $3 = para qué se usa
  if command -v "$1" >/dev/null 2>&1; then
    echo "  ok: $1 instalado ($(command -v "$1"))"
  else
    echo "  falta: $1 — $3"
    echo "         instalar con: brew install $2"
    MISSING=$((MISSING + 1))
  fi
}

echo "== setup-dev: toolchain del harness =="

echo "-- requeridos (el harness no funciona sin esto):"
check bash bash "intérprete de los scripts (el de macOS 3.2 vale)"
check jq jq "lee/escribe feature-list.json"
check git git "checkpoints por iteración"

echo "-- recomendados (verify.sh degrada sin ellos):"
check shellcheck shellcheck "lint completo de scripts (sin él: solo bash -n)"
check bats bats-core "tests del gate (tests/verify.bats, F09)"

if [ "$MISSING" -eq 0 ]; then
  echo "== setup-dev: toolchain completo =="
else
  echo "== setup-dev: faltan $MISSING herramientas (instrucciones arriba) =="
fi
