# Changelog

All notable changes to this project are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Fixed
- `codex-review.sh` works again with a ChatGPT login: the old default model was refused,
  and open stdin could hang the run.
- `commit-lint` CI job no longer fails on the synthetic merge commit GitHub
  creates for `pull_request` events — it now lints with `git rev-list --no-merges`,
  so real commits are validated but the auto-generated `Merge …` commit is skipped.

### Added
- **`project-library` skill** and `docs/PROJECT-LIBRARY.md`: each project builds a small
  set of its own agents and skills (needs, research, author, review, finalize). The
  shared delivery standard is now v3. Its steps include the lessons from the first seven libraries.
- **`template-sync` skill** for Codex (`.agents/skills/`) and Claude (`.claude/skills/`):
  how a project brings in template updates without losing its own instructions.
- **`docs/THREAT-MODEL.md`:** each project states its security posture, and security
  effort follows it.
- `codex-review.sh`: `REVIEW_WIDEN=1` runs one third round on the full mechanism.
- **Decision dashboard dependency:** `scripts/decision-dashboard.sh` fetches the tool at
  the exact commit in `scripts/decision-dashboard.lock` and runs it for this repository.
  `bootstrap.sh` fetches it and only warns if the source is unreachable. The pinned
  version labels the release planning columns by version.
- `docs/ROADMAP.md` (all work, by version) and `docs/planning-deficiencies.md` (findings
  left open after two reviews), plus guides for model dispatch and the dashboard.
- `tests/scripts/run.sh`: checks for the template's own scripts, run by `test.sh`.
- `codex-review.sh`: `REVIEW_CYBER=1` for security work, `CODEX_REVIEW_EFFORT`, and a
  limit of two reviews per plan (exit 4).
- Memory rule (`CLAUDE.md` §8, `AGENTS.md`): durable agent memory lives in the
  claude-mem database. Agents query it on demand through its MCP tools
  (`search` → `timeline` → `get_observations`), save deliberate items through the
  worker's `/api/memory/save` endpoint, and never store secrets. `References`
  moves to §9.

- `docs/` wiki: a low-level reference under `docs/guide/` (plan review, version
  control & changelog, CI/CD & releases, branch protection, scripts, agents),
  indexed by `docs/README.md`.

- `scripts/publish-wiki.sh` (+ `scripts/lib/wiki_render.py`): publish the `docs/`
  wiki to the GitHub repository Wiki, regenerated from `docs/` with link rewriting
  and a generated sidebar — `docs/` stays the single source of truth.

### Changed
- **Delivery standard v2:** reviews stay tightly scoped. After two rounds, medium and
  lower issues are deferred; high or critical issues in both rounds get one wider round,
  then go to the owner. General unit testing waits until the end of a run.
- `codex-review.sh` reports Critical, High, Medium and Low instead of Blocker, Major and Minor.
- **Delivery standard** (`CLAUDE.md` §4): the main session orchestrates and dispatches
  by tier across Claude and Codex; every item is merged through a PR and its branch
  deleted before the next starts; anything over 5 minutes runs once, at the end of a run;
  plans and roadmaps are named by version. This replaces opt-in PRs, date-named plans and
  the older model ladder. The text sits between markers so other repos can carry it.
- `test.sh` runs quick tests by default and everything with `full`. CI runs quick on
  pushes and PRs, and full when started by hand.
- Agents name full model IDs, because the short aliases can point to an older version.
- The SessionStart hook shows bootstrap warnings instead of hiding them.
- Streamlined the README — removed repetition and moved deep detail into the wiki.
- Mandate that **all authorship is attributed to the maintainer**
  (`d0sf3t <github@aradex.io>`) with **no Claude/Anthropic** co-author or
  "Generated with" attribution — `CLAUDE.md` §2 + Definition of done, `AGENTS.md`,
  and the version-control guide.

## [0.1.0] - 2026-06-07

### Added
- Operating contract for humans and AI agents (`CLAUDE.md` + tool-neutral
  `AGENTS.md`): think-before-coding, simplicity-first, surgical changes, strict
  branch-only version control, and a mandatory changelog.
- Plan → review → implement workflow. Non-trivial work is planned in
  `docs/plans/` and reviewed by `scripts/codex-review.sh`, which appends a
  `## Appendix: Plan Review` to the plan. Backends: **`codex exec`** (preferred,
  read-only, non-interactive — never the Codex bridge/MCP), a fallback reviewer
  CLI via `REVIEW_FALLBACK_CMD` (e.g. `advisor`), or the `plan-reviewer` agent.
- `.claude/` harness: shared `settings.json` with a SessionStart hook; agents
  (`planner`, `codex-reviewer`, `plan-reviewer`, `implementer`,
  `changelog-keeper`); slash commands (`/plan`, `/codex-review`, `/release`).
- CI/CD: `ci` (lint, test, Conventional-Commit linting), `changelog` gate, and
  tag-driven `release` workflows; PR/issue templates; inert `CODEOWNERS`.
- `main` is the default branch, with an importable branch-protection ruleset
  (`.github/rulesets/main-branch-protection.json`) and
  `scripts/setup-branch-protection.sh` to set the default branch and apply it.
- Base layout — `src/ tests/ docs/ scripts/ offline/` (git-ignored scratch) —
  plus `VERSIONING.md`, `CONTRIBUTING.md`, MIT `LICENSE`, `.gitignore`,
  `.editorconfig`, and a visually styled `README.md`.

[Unreleased]: https://github.com/OWNER/REPO/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/OWNER/REPO/releases/tag/v0.1.0
