# AGENTS.md

Tool-neutral operating rules for any AI coding agent in this repo. This mirrors
`CLAUDE.md`; that file is the source of truth. If you are Claude Code, read
`CLAUDE.md`. If you are another agent, these are your rules, and you must also
read `CLAUDE.md` §4 ("Delivery standard") before acting: it is written for every
agent, and this file only summarizes it.

## Core principles

- **Think before coding.** State assumptions and trade-offs; ask when unclear.
- **Simplicity first.** Minimum code, no speculative abstractions.
- **Surgical changes.** Touch only what the task needs; match existing style; no
  drive-by refactors.
- **Honesty.** Report real test results. Never claim unverified success.

## Delivery standard (summary of `CLAUDE.md` §4)

- **Orchestrate by tier.** The main session dispatches subagents by complexity.
  Top, used rarely: Fable, Mythos for cyber, or Astra. Middle, for most reasoning:
  Opus 5.6, Sol 6.1/6.2, or Sol 6 with Daybreak for cyber. Floor, for
  straightforward work: Sonnet 5.6 or Terra 6.1/6.2.
- **Use both providers.** The family that did not write the work reviews it.
- **One item at a time:** execute, commit, PR, merge, delete the branch.
- **Defer testing to the end of a run.** In between, only highly targeted, narrow unit
  tests. General unit testing, long suites and gates run once, after the last item.
  Testing stays under about 10% of development time.
- **Name plans and roadmaps by version**, not date. Every item has a version.
- **Medium or larger work needs a reviewed plan.** Keep reviews tight. After two
  rounds, medium and lower issues go to `docs/planning-deficiencies.md`, audited at the
  end of the run. High or critical issues in both rounds: widen to the full mechanism
  for one more round, then bring it to the owner.
- **Match security effort to the threat posture** in `docs/THREAT-MODEL.md`. Never
  over-engineer it for internal or in-development work.
- **Keep docs, the knowledge graph and the decision dashboard current.** Owner
  questions go to the dashboard, not into chat.
- **Each project keeps a small library of its own agents and skills.** The
  `project-library` skill builds it; `docs/PROJECT-LIBRARY.md` lists it.
- **Template updates** come in through the `template-sync` skill in `.agents/skills/`.

## Version control

- Work on a branch; never commit to `main`/`master` directly.
- [Conventional Commits](https://www.conventionalcommits.org): `type(scope): subject`.
- Atomic, green commits. No secrets in history. `git push -u origin <branch>`.
- **Attribute all authorship to the maintainer** — `d0sf3t <github@aradex.io>`
  (`user.name`/`user.email`). Never add a `Co-Authored-By: Claude`/Anthropic
  trailer or a "Generated with Claude Code" line to any commit or PR.
- Every finished item gets a PR, is merged once checks pass, and its branch is deleted.

## Changelog

- Update `CHANGELOG.md` (`Unreleased`) in the **same commit** as any user-visible
  change. Format: [Keep a Changelog](https://keepachangelog.com).

## Plan review

1. Write the plan to `docs/plans/vX.Y.Z-<slug>.md` (`docs/plans/TEMPLATE.md`).
2. Review it with `scripts/codex-review.sh <plan>`, which runs `codex exec`
   read-only and appends a `## Appendix: Plan Review` section.
3. If Codex wrote the plan, a Claude reviewer reviews it instead and appends the same section.

Not an interactive Codex session, and not the Codex bridge, MCP or IDE integration.
The reviewer edits nothing. The review is committed with the plan.

## Memory

- Durable memory lives in the **claude-mem** database (`CLAUDE.md` §8), not in
  notes files. Search it before non-trivial work.
- Save only deliberate, important items: decisions, non-obvious gotchas, measured
  environment facts, and state not recorded elsewhere. Date each one and give the
  why and how to apply. Never save secrets.
- Without the claude-mem MCP tools, use the worker's HTTP API: read with
  `GET /api/search?query=…` and write with `POST /api/memory/save`
  (`{title, text, project}`). The port is `CLAUDE_MEM_WORKER_PORT` in
  `~/.claude-mem/settings.json`.

## Layout

`src/` source · `tests/` tests · `docs/` docs & plans · `scripts/` automation ·
`offline/` git-ignored scratch · `.github/` CI/CD. See `CLAUDE.md` §5.

## Done means

An item: builds, lints and passes quick tests; changelog and docs updated; medium or
larger work has a reviewed plan; no secrets; merged, with the branch gone. A run: the
full suite passes on `main`, deficiencies are audited, and nothing is left open.
