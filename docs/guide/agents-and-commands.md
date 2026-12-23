# Agents & commands

The [`.claude/`](../../.claude) directory configures Claude Code for this repo:
shared settings, role agents, and slash commands. They encode the workflow so an
agent follows the same contract a human does.

## Settings — `.claude/settings.json`

- **SessionStart hook** — runs `./scripts/bootstrap.sh` on `startup|resume` so a
  fresh session/container has its environment ready (failures never block the
  session; the last lines of stderr are shown).
- **Permissions** — pre-allows the common git + script invocations (no prompt for
  routine work) and **denies reading** secrets and scratch: `./offline/**`,
  `.env`, `*.pem`, `**/secrets/**`.
- `.claude/settings.local.json` is git-ignored for personal overrides.

## Agents — `.claude/agents/`

Each agent is a focused role with a minimal toolset. They chain
**plan → review → implement**. The main session orchestrates and dispatches them.
Each pins the model that fits its usual task, by full ID because the short aliases can
lag; see [model dispatch](./model-dispatch.md):

| Agent | Model | Tools | Does | Does not |
|-------|-------|-------|------|----------|
| [`planner`](../../.claude/agents/planner.md) | Opus 5.6 | Read, Grep, Glob, Bash, Write | Research, then write a grounded plan into `docs/plans/`. | Touch `src/` or implement. |
| [`codex-reviewer`](../../.claude/agents/codex-reviewer.md) | Sonnet 5.6 | Bash, Read | Run `scripts/codex-review.sh`; summarize the verdict/blockers; hand off to `plan-reviewer` on exit `3`. | Write the review itself or implement. |
| [`plan-reviewer`](../../.claude/agents/plan-reviewer.md) | Opus 5.6 | Read, Edit | Review plans that Codex wrote, or any plan when no review CLI exists; append the same appendix. | Implement; use an interactive Codex session or the bridge/MCP. |
| [`implementer`](../../.claude/agents/implementer.md) | Sonnet 5.6 | Read, Grep, Glob, Edit, Write, Bash | Implement an approved plan surgically, with tests + changelog. | Start before blockers are resolved; commit to `main`. |
| [`changelog-keeper`](../../.claude/agents/changelog-keeper.md) | Sonnet 5.6 | Read, Edit, Bash | Keep `CHANGELOG.md` honest; cut SemVer releases. | Invent entries. |

The pinned model is the usual case, not a ceiling. Move whole-codebase, direction-setting
work to the top tier, and implementation with real cross-module reasoning to the middle
tier.

## Slash commands — `.claude/commands/`

| Command | Effect |
|---------|--------|
| [`/plan <task>`](../../.claude/commands/plan.md) | Research and draft a plan into `docs/plans/`; reminds you to review before coding. |
| [`/codex-review <plan>`](../../.claude/commands/codex-review.md) | Run `scripts/codex-review.sh` on a plan and summarize the appendix. |
| [`/release [bump]`](../../.claude/commands/release.md) | Roll `Unreleased` into a versioned section and prep the release commit/tag. |

## Project skill: `project-library`

[`.agents/skills/project-library/SKILL.md`](../../.agents/skills/project-library/SKILL.md) builds the
project's own small set of agents and skills: define the needs, research, author, review, finalize. Ask
for it with "build the project library". The result is listed in
[`PROJECT-LIBRARY.md`](../PROJECT-LIBRARY.md). The agents above are the template's workflow roles; the
library adds what only this project needs.

Skills are one file for both CLIs. An agent has a Markdown file in `.claude/agents/` with the
instructions, and a short TOML file in `.codex/agents/` that points to it. Codex loads project agents
only when the project is trusted.

## Project skill: `template-sync`

[`.agents/skills/template-sync/SKILL.md`](../../.agents/skills/template-sync/SKILL.md) tells an
agent how to bring template updates into a project by merging, not overwriting. Codex reads it
from `.agents/skills/`; Claude Code reads the same file through a symlink in `.claude/skills/`.
Ask for it with "sync the template". The "Template sync" row of the bindings table records the
last template commit merged.

## Typical flow

```
/plan add rate limiting
  → planner writes docs/plans/v1.3.0-rate-limiting.md
/codex-review docs/plans/v1.3.0-rate-limiting.md
  → codex-reviewer runs the script → "## Appendix: Plan Review" appended
  → (no Codex installed? → plan-reviewer appends it instead)
resolve findings (two rounds normally), then implement on a feat/ branch
  → implementer: code + quick tests + CHANGELOG, Conventional commits
PR → merge → delete the branch → next item
after the last item: scripts/test.sh full, audit docs/planning-deficiencies.md
/release minor
  → changelog-keeper cuts vX.Y.0
```

## Keeping it consistent

`CLAUDE.md` is the source of truth; `AGENTS.md` mirrors it for non-Claude tools.
When you change the workflow, update both and the relevant agent/command file so
the encoded behavior matches the written contract. The text between the
`delivery-standard` markers is shared with other repositories: change it here first,
then copy it to them.
