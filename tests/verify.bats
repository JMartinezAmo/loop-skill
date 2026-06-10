#!/usr/bin/env bats
# Tests del gate (scripts/verify.sh).
# Sintaxis función + comentario "# @test" (bats-core la reconoce) en lugar de
# @test "..." porque el fallback sin bats es `bash -n` y @test no es bash válido.
# Sandbox por test en BATS_TEST_TMPDIR — lo crea y limpia bats, sin rm -rf.

setup() {
  REPO="$BATS_TEST_DIRNAME/.."
  SB="$BATS_TEST_TMPDIR/sandbox"
  mkdir -p "$SB/.claude" "$SB/scripts" "$SB/.loop-state"
  for f in CLAUDE.md SPEC.md PLAN-LOOP.md claude-progress.md; do
    cp "$REPO/$f" "$SB/$f"
  done
  cp "$REPO/.claude/loop.md" "$SB/.claude/loop.md"
  cp "$REPO/scripts/verify.sh" "$SB/scripts/verify.sh"
  # seed mínimo: una feature pending con verify trivial
  printf '%s\n' '{"features":[{"id":"F01","title":"seed","detail":"d","status":"pending","verify":"true"}]}' \
    > "$SB/feature-list.json"
}

seed_limpio_pasa() { # @test
  run "$SB/scripts/verify.sh"
  [ "$status" -eq 0 ]
}

feature_list_invalido_falla() { # @test
  printf '%s\n' '{"features":[{"id":"F01","title":"x","detail":"d","status":"inventado","verify":"true"}]}' \
    > "$SB/feature-list.json"
  run "$SB/scripts/verify.sh"
  [ "$status" -ne 0 ]
}

pass_con_verify_roto_falla() { # @test
  printf '%s\n' '{"features":[{"id":"F01","title":"x","detail":"d","status":"pass","verify":"false"}]}' \
    > "$SB/feature-list.json"
  run "$SB/scripts/verify.sh"
  [ "$status" -ne 0 ]
}

contador_superado_falla() { # @test
  echo 11 > "$SB/.loop-state/iteration"
  run "$SB/scripts/verify.sh"
  [ "$status" -ne 0 ]
}
