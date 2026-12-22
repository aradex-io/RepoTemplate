#!/usr/bin/env bash
#
# codex-review.sh — Review an implementation plan and append the review to the
# plan file as a "## Appendix: Plan Review" section.
#
# Per CLAUDE.md §4, plan reviews MUST be produced as an APPENDIX written to the
# plan markdown file (version-controlled), via a NON-interactive, READ-ONLY
# reviewer — never an interactive Codex session and never the Codex "bridge" /
# Codex MCP / IDE integration.
#
# Review backends, tried in order (override with REVIEW_BACKEND=codex|advisor|none):
#   1. codex     — `codex exec` (OpenAI Codex CLI). Preferred.
#   2. advisor   — fallback CLI: $REVIEW_FALLBACK_CMD (default "advisor") that
#                  reads the prompt on stdin and writes the review to stdout.
#   3. (none)    — no review CLI found: stop and tell the caller to install one
#                  or run the `plan-reviewer` agent, which appends the appendix
#                  itself. We never fabricate a review.
#
# Env:
#   CODEX_REVIEW_MODEL   model for codex exec       (default: gpt-6.1-sol)
#   CODEX_REVIEW_EFFORT  reasoning effort           (default: xhigh)
#   REVIEW_CYBER=1       security work: Sol 6 with Daybreak enabled
#   REVIEW_WIDEN=1       third and last round, reviewing the full mechanism
#   REVIEW_BACKEND       force a backend            (default: auto)
#   REVIEW_FALLBACK_CMD  fallback reviewer command  (default: advisor)
#
# A plan normally gets two reviews (CLAUDE.md §4). A third run is refused (exit 4)
# unless REVIEW_WIDEN=1 asks for the one widened round, which is only for plans with
# high or critical issues in both rounds. A fourth is always refused. Failed runs do
# not count.
#
# Usage:
#   scripts/codex-review.sh docs/plans/v1.2.0-my-feature.md
#
set -euo pipefail

PLAN_FILE="${1:-}"
if [[ -z "${PLAN_FILE}" ]]; then
  echo "Usage: scripts/codex-review.sh <path-to-plan.md>" >&2
  exit 2
fi
[[ -f "${PLAN_FILE}" ]] || { echo "error: plan file not found: ${PLAN_FILE}" >&2; exit 1; }

MAX_ROUNDS=2
# "Codex Review" is the heading older plans used.
ROUNDS="$(grep -cE '^## Appendix: (Plan|Codex) Review' "${PLAN_FILE}" || true)"
WIDEN="${REVIEW_WIDEN:-0}"
if (( ROUNDS > MAX_ROUNDS )); then
  echo "error: ${PLAN_FILE} already had its widened round. No more reviews." >&2
  echo "  High or critical issues still open: bring them to the owner for manual review." >&2
  echo "  Medium or lower: record them in docs/planning-deficiencies.md (CLAUDE.md §4)." >&2
  exit 4
elif (( ROUNDS == MAX_ROUNDS )) && [[ "${WIDEN}" != 1 ]]; then
  echo "error: ${PLAN_FILE} already has ${ROUNDS} reviews; the limit is ${MAX_ROUNDS}." >&2
  echo "  Medium or lower issues left: record them in docs/planning-deficiencies.md and continue." >&2
  echo "  High or critical issues in both rounds: fix the cause across the full mechanism, then" >&2
  echo "  run one more round with REVIEW_WIDEN=1 (CLAUDE.md §4)." >&2
  exit 4
elif (( ROUNDS < MAX_ROUNDS )) && [[ "${WIDEN}" == 1 ]]; then
  echo "error: REVIEW_WIDEN=1 is only for a third round; ${PLAN_FILE} has ${ROUNDS} review(s)." >&2
  exit 2
fi

CODEX_EFFORT="${CODEX_REVIEW_EFFORT:-xhigh}"
CODEX_CYBER=()
if [[ "${REVIEW_CYBER:-0}" == 1 ]]; then
  CODEX_MODEL="${CODEX_REVIEW_MODEL:-gpt-6-sol}"
  CODEX_CYBER=(--cyber-access-program daybreak_blue)
else
  CODEX_MODEL="${CODEX_REVIEW_MODEL:-gpt-6.1-sol}"
fi
REVIEW_BACKEND="${REVIEW_BACKEND:-auto}"
REVIEW_FALLBACK_CMD="${REVIEW_FALLBACK_CMD:-advisor}"

TMP_REVIEW="$(mktemp -t plan-review.XXXXXX)"
trap 'rm -f "${TMP_REVIEW}"' EXIT

read -r -d '' INSTRUCTIONS <<'EOF' || true
You are a principal engineer reviewing the implementation plan below. Find the
problems that matter before any code is written.

Review for: correctness, completeness, hidden complexity, failure modes, data risk,
testability, rollback, and adherence to the repository's CLAUDE.md rules (version
control, changelog, surgical changes, testing deferred to the end of a run). Judge
security only against docs/THREAT-MODEL.md, if it exists: a finding that needs an
attacker it rules out is not a finding.

Prefer the simplest fix. Do not ask for machinery the change does not need.

SCOPE_TEXT

Output ONLY GitHub-flavored Markdown to be pasted verbatim as an appendix. Do
not edit any files. Use exactly this structure:

### Verdict
One of: Approve / Approve with changes / Request changes — plus one sentence why.

### Strengths
Bullets.

### Issues
Numbered, by severity (Critical > High > Medium > Low): problem, why it matters, fix.

### Test coverage gaps
Bullets.

### Open questions
Bullets.

--- BEGIN PLAN ---
EOF

if (( ROUNDS == 0 )); then
  SCOPE="Scope: this plan and the code it touches. Stay inside it."
elif (( ROUNDS == 1 )); then
  SCOPE="Scope: this is round 2. Check whether the findings in the appended review were
resolved. Raise a new issue only if it is critical or high."
else
  SCOPE="Scope: this is the last round, and it is wide on purpose. Two narrow rounds both
found critical or high issues. Review the full mechanism the plan changes, end to end,
including the existing code around it, and look for the shared cause. If the design
itself is wrong, say so and name the simplest design that works."
fi
PROMPT="${INSTRUCTIONS/SCOPE_TEXT/${SCOPE}}"$'\n'"$(cat "${PLAN_FILE}")"$'\n'"--- END PLAN ---"

# Resolve which backend to use.
resolve_backend() {
  case "${REVIEW_BACKEND}" in
    codex|advisor|none) echo "${REVIEW_BACKEND}" ;;
    auto)
      if command -v codex >/dev/null 2>&1; then echo codex
      elif command -v "${REVIEW_FALLBACK_CMD}" >/dev/null 2>&1; then echo advisor
      else echo none; fi ;;
    *) echo "${REVIEW_BACKEND}" ;;
  esac
}
BACKEND="$(resolve_backend)"

case "${BACKEND}" in
  codex)
    command -v codex >/dev/null 2>&1 || { echo "error: REVIEW_BACKEND=codex but 'codex' not found." >&2; exit 127; }
    echo ">> reviewing ${PLAN_FILE} via codex exec (read-only)..." >&2
    codex exec \
      --model "${CODEX_MODEL}" \
      -c model_reasoning_effort="${CODEX_EFFORT}" \
      ${CODEX_CYBER[@]+"${CODEX_CYBER[@]}"} \
      --sandbox read-only \
      --skip-git-repo-check \
      --output-last-message "${TMP_REVIEW}" \
      "${PROMPT}" </dev/null >&2
    LABEL="codex exec (model: ${CODEX_MODEL}${CODEX_CYBER[*]:+, Daybreak})"
    ;;
  advisor)
    command -v "${REVIEW_FALLBACK_CMD}" >/dev/null 2>&1 || { echo "error: fallback reviewer '${REVIEW_FALLBACK_CMD}' not found." >&2; exit 127; }
    echo ">> codex unavailable — reviewing via fallback CLI '${REVIEW_FALLBACK_CMD}'..." >&2
    printf '%s\n' "${PROMPT}" | "${REVIEW_FALLBACK_CMD}" > "${TMP_REVIEW}"
    LABEL="${REVIEW_FALLBACK_CMD} (fallback CLI)"
    ;;
  none)
    cat >&2 <<MSG
error: no review CLI available.
  Fix one of:
    * install the OpenAI Codex CLI:  npm install -g @openai/codex   (then 'codex login' or set OPENAI_API_KEY)
    * provide a fallback reviewer:   REVIEW_FALLBACK_CMD=<your-cli> scripts/codex-review.sh ${PLAN_FILE}
    * run the 'plan-reviewer' agent in Claude Code — it reviews this plan and
      appends the same '## Appendix: Plan Review' section (CLAUDE.md §4).
MSG
    exit 3
    ;;
  *)
    echo "error: unknown REVIEW_BACKEND='${REVIEW_BACKEND}'" >&2; exit 2 ;;
esac

[[ -s "${TMP_REVIEW}" ]] || { echo "error: reviewer produced an empty review; not modifying ${PLAN_FILE}" >&2; exit 1; }

STAMP="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
{
  printf '\n\n---\n\n'
  printf '## Appendix: Plan Review (%s)\n\n' "${STAMP}"
  printf '<!-- Generated by %s — read-only, non-interactive. Do not hand-edit this appendix. -->\n\n' "${LABEL}"
  cat "${TMP_REVIEW}"
  printf '\n'
} >> "${PLAN_FILE}"

echo ">> appended review (${LABEL}) to ${PLAN_FILE}" >&2
echo ">> review $((ROUNDS + 1)) (normal limit ${MAX_ROUNDS}). Read it, then follow CLAUDE.md §4 for what is open." >&2
