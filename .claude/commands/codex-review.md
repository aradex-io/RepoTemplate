---
description: Run the review of a plan (two rounds, plus one widened round if needed) and append it as an appendix
argument-hint: <path to docs/plans/*.md>
allowed-tools: Bash(scripts/codex-review.sh:*), Read
---

Run the Codex plan review (CLAUDE.md §4) for: **$ARGUMENTS**

Execute:

```
scripts/codex-review.sh $ARGUMENTS
```

This runs `codex exec` (non-interactive, read-only) and appends a
`## Appendix: Plan Review` section to the plan file. Then read the appendix and
summarize the verdict plus any Critical/High issues I must resolve before
implementing. For security work, set `REVIEW_CYBER=1`. If it exits 4, the rounds are
used up: record medium and lower findings in `docs/planning-deficiencies.md`. If rounds 1 and 2 both
had critical or high issues, fix the cause across the full mechanism and run once more with
`REVIEW_WIDEN=1`. If that round still has them, bring it to the owner.

Do NOT use an interactive Codex session or the Codex bridge/MCP. Do NOT let Codex
edit files.
