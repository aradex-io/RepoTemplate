# Model dispatch

How to apply the tier table in [`CLAUDE.md`](../../CLAUDE.md) §4: exact model names, how to launch each
one, and how to split work between providers.

## Model names

Checked on 2026-12-21 with Codex CLI 0.172.0 (ChatGPT login) and Claude Code 2.1.316.

| Tier | Claude | Codex |
|------|--------|-------|
| Top | alias `fable`; cyber: `claude-mythos-5-2` | `gpt-6-astra` (listed, not tested) |
| Middle | `claude-opus-5-6` | `gpt-6.1-sol`, `gpt-6.2-sol` |
| Middle, cyber | `claude-opus-5-6` | `gpt-6-sol` with `--cyber-access-program daybreak_blue` |
| Floor | `claude-sonnet-5-6` | `gpt-6.1-terra` |

- **`gpt-6.2-terra` was refused** for ChatGPT accounts. Use 6.1 until it is accepted.
- **The `opus` and `sonnet` aliases resolved to version 5.5.** The agents in `.claude/agents/` therefore
  name full model IDs. A dispatch that only accepts an alias gets the older model; use an agent with a
  pinned ID when the version matters.

When models change, update this page, `.claude/agents/*.md` and the defaults in `scripts/codex-review.sh`.

## Launching Codex

Use the `codex-interop` skill's launcher, which catches the silent failures. The direct form is:

```bash
codex exec -m gpt-6.1-sol -c model_reasoning_effort=xhigh \
  --sandbox read-only --skip-git-repo-check \
  --output-last-message <new-file> "<brief>" </dev/null
```

- For cyber work use `-m gpt-6-sol --cyber-access-program daybreak_blue`.
- `</dev/null` matters: with stdin open, the command can hang.
- `--sandbox read-only` for reviews; `workspace-write` only for a job that owns its own working tree.
- An empty output file means the job did not run, whatever the exit code says.

## Splitting work

| Situation | Split |
|-----------|-------|
| A plan or a risky diff | One family writes, the other reviews |
| A large, well-specified change | Orchestrator plans, a floor-tier peer implements, the orchestrator checks |
| A hard question with no clear answer | Both families answer independently; compare before sharing either answer |
| Long logs, wide searches, bulk edits | Floor tier, on whichever provider has more usage left |
| Independent parts of a feature | One writer per part, each in its own worktree |

Keep about three peers running at once at most. More than that is hard to check properly.

## The brief

```
ROLE:    what the agent is, and whether it may write
GOAL:    the outcome, in one or two sentences
READ:    files and docs to start from
KNOWN:   facts already established, and what was ruled out
RULES:   scope limits, files not to touch, no commits, no secrets
DELIVER: the exact output, and where it goes
CHECK:   how the result will be accepted
```
