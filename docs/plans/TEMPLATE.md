# Plan: <title>

- **Target version:** <vX.Y.Z> (<patch | minor | major>)
- **Written:** <YYYY-MM-DD>
- **Author:** <name / agent>
- **Status:** Draft <!-- Draft | Reviewed | Approved | Implemented -->
- **Branch:** <feat/...>

## 1. Goal
What outcome are we after, and why now? One paragraph. Include the success
criteria — how we'll know it's done.

## 2. Context
What exists today that's relevant (files, modules, constraints). Link code with
`path:line`. State assumptions explicitly.

## 3. Approach
The chosen design, step by step. Keep it simple and surgical.

### Alternatives considered
At least one rejected option and why.

### Decision tree
Leave out if nothing in the approach depends on what you find.

| Fork | Evidence | Then do | Stop or fall back when |
|------|----------|---------|------------------------|

### Dispatch
| Task | Tier / model | Reviewer (other family) | Depends on |
|------|--------------|-------------------------|------------|

## 4. Files touched
- `path/to/file` — what changes and why.

## 5. Test strategy
- **During the run:** highly targeted, narrow unit tests that must pass before merging.
- **At the end of the run:** what the full suite must cover. Nothing over 5 minutes
  runs before then.

New tests go in `tests/`.

## 6. Risks & mitigations
Failure modes and data concerns, and how each is mitigated. Security as far as
`docs/THREAT-MODEL.md` calls for it.

## 7. Rollout & rollback
How it ships and how to back it out safely.

## 8. Out of scope
Explicitly not doing.

## 9. Open questions
Anything needing a human decision. Post it to the decision dashboard too.

<!--
Name this file for its version: docs/plans/vX.Y.Z-<slug>.md.
After writing this plan, run:
    scripts/codex-review.sh docs/plans/<this-file>.md
It will append a "## Appendix: Plan Review" section below via `codex exec`
(read-only), or a fallback reviewer / the plan-reviewer agent if Codex is not
installed. Two rounds normally. Resolve the findings, or record medium and lower ones in
docs/planning-deficiencies.md, before implementing (CLAUDE.md §4).
-->
