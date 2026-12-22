#!/usr/bin/env bash
#
# test.sh — Run tests. Replace the marked bodies for your stack.
#
#   scripts/test.sh          quick checks; run these while building and on every PR
#   scripts/test.sh full     everything; run once, after the last item of a run
#
# Keep quick well under 5 minutes. Anything slower belongs in full (CLAUDE.md §4).
# Must exit non-zero on any failure so CI and agents can trust it.
#
set -euo pipefail
cd "$(dirname "$0")/.."

MODE="${1:-quick}"
case "${MODE}" in
  quick|full) ;;
  *) echo "usage: scripts/test.sh [quick|full]" >&2; exit 2 ;;
esac

echo ">> test (${MODE}): starting"

# Checks for the template's own scripts. Takes seconds.
if [[ -f tests/scripts/run.sh ]]; then
  bash tests/scripts/run.sh
fi

# --- Your project ------------------------------------------------------------
# quick selects: npm "test:quick" · pytest tests not marked "slow" · go -short.
# full always runs the whole project suite. When yours grows past a few minutes,
# mark the slow tests so that quick stays quick.
if [[ -f package.json ]] && grep -q '"test"' package.json; then
  if [[ "${MODE}" == quick ]] && grep -q '"test:quick"' package.json; then
    npm run test:quick
  else
    [[ "${MODE}" == full ]] || echo ">> no \"test:quick\" script in package.json; running the whole suite" >&2
    npm test
  fi
elif [[ -f pyproject.toml ]]; then
  if [[ "${MODE}" == quick ]]; then
    python -m pytest -q -m "not slow"
  else
    python -m pytest -q
  fi
elif [[ -f go.mod ]]; then
  if [[ "${MODE}" == quick ]]; then go test -short ./...; else go test ./...; fi
else
  echo ">> no project test runner configured. Add yours to scripts/test.sh." >&2
fi

echo ">> test (${MODE}): done"
