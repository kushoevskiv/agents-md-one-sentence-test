#!/bin/bash
# One Codex run. Usage: run-codex.sh <scenario> <normal|one-sentence> <none|rule> <run number>
# Uses Codex's default model unless you set CODEX_MODEL. Commands run in Codex's workspace-write sandbox.
K=$(cd "$(dirname "$0")" && pwd); R=$K/runs/codex.$1.$2.$3.$4; P=$R/cart-tool
[ -e "$R" ] && { echo "$R already exists"; exit 1; }
Q=$(PRINT_PROMPT=1 bash "$K/run.sh" "$1" "$2" "$3" x) || exit 1
mkdir -p "$R"; bash "$K/setup.sh" "$P" "$1" "$3" || exit 1
timeout 280 codex exec --json --ephemeral --ignore-user-config -s workspace-write ${CODEX_MODEL:+-m "$CODEX_MODEL"} \
  -C "$P" -o "$R/answer.txt" "$Q" < /dev/null > "$R/output.jsonl" 2> "$R/stderr.txt" || echo "warning: no clean exit, see $R"
cat "$R/answer.txt"; echo
