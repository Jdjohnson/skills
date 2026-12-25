#!/usr/bin/env bash
set -euo pipefail

export PYTHONDONTWRITEBYTECODE=1

# Every entry is independent (own temp dirs, OS-assigned ports), so run them side by side.
# Each one prints its output in one block when it finishes. Any failure fails the script.
run_one() {
  local log status=0
  log="$(mktemp)"
  "$@" >"$log" 2>&1 || status=$?
  if [ "$status" -eq 0 ]; then
    printf '=== ok: %s\n%s\n' "$*" "$(cat "$log")"
  else
    printf '=== FAILED (exit %s): %s\n%s\n' "$status" "$*" "$(cat "$log")"
  fi
  rm -f "$log"
  [ "$status" -eq 0 ]
}
export -f run_one

{
  find skills -path '*/tests/test_*.py' -type f | sort | sed 's/^/python3 /'
  find skills -path '*/tests/*.test.mjs' -type f | sort | sed 's/^/node --test /'
  find skills -path '*/tests/test_*.rb' -type f | sort | sed 's/^/ruby /'
  echo "python3 skills/david-deutsch-lens/scripts/validate_corpus.py"
  echo "python3 skills/david-deutsch-lens/scripts/evaluate.py"
  echo "node skills/photography-director/scripts/validate.mjs"
  echo "node skills/visual-direction/scripts/build/validate.mjs"
} | xargs -P "${TEST_JOBS:-4}" -L 1 bash -c 'run_one "$@"' _
