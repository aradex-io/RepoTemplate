#!/usr/bin/env bash
# Checks for scripts/: the dashboard dependency, the review cap and the test modes.
# Uses throwaway git repositories and a stub codex, so it needs no network or accounts.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT
unset DECISION_DASHBOARD_HOME DECISION_DASHBOARD_SOURCE REVIEW_CYBER CODEX_REVIEW_MODEL REVIEW_BACKEND
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t

fails=0
# expect <name> <wanted exit code> <text the output must contain> <command...>
expect() {
  local name="$1" want="$2" text="$3" out rc=0; shift 3
  out="$("$@" 2>&1)" || rc=$?
  if [[ "${rc}" == "${want}" && "${out}" == *"${text}"* ]]; then echo "ok   ${name}"
  else echo "FAIL ${name}: exit ${rc}, wanted ${want} and '${text}'"; echo "${out}" | sed 's/^/     /'; fails=$((fails + 1)); fi
}

# --- decision-dashboard.sh ---------------------------------------------------
# A stand-in tool that prints its arguments, and stdin for rfi-add.
src="${WORK}/tool source"; mkdir -p "${src}/bin"; git init -q "${src}"
cat > "${src}/bin/decision-dashboard" <<'PY'
import sys
print("ONE", sys.argv[1:], sys.stdin.read() if sys.argv[-1] == "-" else "")
sys.exit(7 if "--strict" in sys.argv else 0)
PY
git -C "${src}" add -A; git -C "${src}" commit -qm one; one="$(git -C "${src}" rev-parse HEAD)"
sed -i 's/ONE/TWO/' "${src}/bin/decision-dashboard"; git -C "${src}" commit -qam two
two="$(git -C "${src}" rev-parse HEAD)"

app="${WORK}/my app"; mkdir -p "${app}/scripts" "${app}/sub dir"
cp "${ROOT}/scripts/decision-dashboard.sh" "${app}/scripts/"
pin() { printf 'source=%s\nref=%s\n' "${src}" "$1" > "${app}/scripts/decision-dashboard.lock"; }
dd() { "${app}/scripts/decision-dashboard.sh" "$@"; }

pin main;    expect "a branch name is not a pin" 2 "40-character" dd fetch
pin "${one}"
expect "an unreachable source is reported" 3 "cannot clone" env DECISION_DASHBOARD_SOURCE="${WORK}/none" "${app}/scripts/decision-dashboard.sh" fetch
expect "fetch installs the pin" 0 "fetched ${one:0:12}" dd fetch
expect "check needs a config" 2 "has no dashboard yet" dd check
echo '{}' > "${app}/dashboard.json"
expect "check uses this repo's config" 0 "${app}/dashboard.json" bash -c 'cd "$1/sub dir" && ../scripts/decision-dashboard.sh check' _ "${app}"
expect "the tool's exit code is kept" 7 "ONE" dd check --strict
expect "stdin reaches the tool" 0 "a question" bash -c 'echo "a question" | "$1/scripts/decision-dashboard.sh" rfi-add -' _ "${app}"
expect "a cached pin works offline" 0 "ONE" env DECISION_DASHBOARD_SOURCE="${WORK}/none" "${app}/scripts/decision-dashboard.sh" check
pin "${two}"; expect "a new pin is fetched" 0 "TWO" dd check
pin "${one}"; expect "the old pin still works" 0 "ONE" dd check
expect "a checkout at another commit is refused" 3 "left untouched" env DECISION_DASHBOARD_HOME="${src}" "${app}/scripts/decision-dashboard.sh" check
echo '#' >> "${app}/.tools/decision-dashboard/${one}/bin/decision-dashboard"
expect "an edited cache is refused" 3 "was modified" dd check
rm -rf "${app}/.tools"
( for _ in 1 2 3 4; do dd fetch & done; wait ) >/dev/null 2>&1
expect "parallel fetches leave one good copy" 0 "ONE" dd check
expect "no staging directories remain" 0 "${one}" ls -A "${app}/.tools/decision-dashboard"
[[ "$(ls -A "${app}/.tools/decision-dashboard")" == "${one}" ]] || { echo "FAIL leftovers in the cache"; fails=$((fails + 1)); }

# --- codex-review.sh ---------------------------------------------------------
stub="${WORK}/bin"; mkdir -p "${stub}"
cat > "${stub}/codex" <<'SH'
#!/usr/bin/env bash
echo "ARGS ${*:1:8}"
cat >/dev/null   # hangs unless the script closes stdin
[[ -n "${STUB_EMPTY:-}" ]] && exit 0
while [[ $# -gt 0 ]]; do [[ "$1" == --output-last-message ]] && echo "### Verdict" > "$2"; shift; done
SH
chmod +x "${stub}/codex"
plan="${WORK}/v1.0.0-x.md"; echo "# Plan" > "${plan}"
review() { PATH="${stub}:${PATH}" "${ROOT}/scripts/codex-review.sh" "${plan}"; }
STUB_EMPTY=1 expect "an empty review fails" 1 "empty review" review
expect "a failed review leaves the plan alone" 0 "# Plan" cat "${plan}"
REVIEW_WIDEN=1 expect "no widened round before round 2" 2 "only for a third round" review
expect "round 1" 0 "gpt-6.1-sol" review
REVIEW_CYBER=1 expect "round 2, cyber" 0 "daybreak_blue" review
expect "round 3 is refused" 4 "REVIEW_WIDEN=1" review
REVIEW_WIDEN=1 expect "one widened round" 0 "review 3" review
REVIEW_WIDEN=1 expect "round 4 is always refused" 4 "owner for manual review" review

# --- shared skills -----------------------------------------------------
for skill in template-sync project-library; do
  expect "${skill} is a link, not a copy" 0 "../../.agents/skills/${skill}" readlink "${ROOT}/.claude/skills/${skill}"
  expect "Claude and Codex share one ${skill} file" 0 "name: ${skill}" cat "${ROOT}/.claude/skills/${skill}/SKILL.md"
done

# --- test.sh -----------------------------------------------------------------
expect "an unknown test mode is refused" 2 "usage" "${ROOT}/scripts/test.sh" everything
cp "${ROOT}/scripts/test.sh" "${app}/scripts/"
printf '#!/usr/bin/env bash\necho "NPM $*"; [[ "$1" != test ]] || exit 5\n' > "${stub}/npm"; chmod +x "${stub}/npm"
modes() { PATH="${stub}:${PATH}" "${app}/scripts/test.sh" "$@"; }
echo '{"scripts":{"test":"x","test:quick":"y"}}' > "${app}/package.json"
expect "quick runs the project's quick tests" 0 "NPM run test:quick" modes
expect "full runs the whole suite and keeps its failure" 5 "NPM test" modes full
echo '{"scripts":{"test":"x"}}' > "${app}/package.json"
expect "quick says when there is no quick subset" 5 "running the whole suite" modes

if (( fails > 0 )); then echo "${fails} check(s) failed"; exit 1; fi
