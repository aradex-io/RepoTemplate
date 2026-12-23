# CLAUDE.md

Operating contract for AI coding agents (Claude Code, and compatible) working in
this repository. Read this fully before doing anything. These rules are
**mandatory**, not advisory. When a rule here conflicts with a request, surface
the conflict and stop — do not silently override it.

> Language-agnostic peers live in `AGENTS.md` (same rules, tool-neutral). Keep
> the two in sync; this file is the source of truth.

---

## 1. Prime directives

1. **Think before coding.** State assumptions, surface trade-offs, name the
   files you intend to touch. If the request is ambiguous, ask — do not guess.
2. **Simplicity first.** No speculative features, no single-use abstractions, no
   frameworks you don't need yet. Write the minimum code that satisfies the
   requirement and the tests.
3. **Surgical changes.** Touch only what the task requires. Match the surrounding
   style. No drive-by refactors, no reformatting unrelated lines, no dependency
   bumps that aren't part of the task.
4. **Leave it more coherent than you found it.** Every change should keep the
   tree buildable, tested, documented, and version-controlled.
5. **Be honest about state.** If tests fail, say so with output. If you skipped a
   step, say that. Never report "done" for work you did not verify.
6. **Orchestrate, and match the model to the task.** The main session dispatches
   subagents, each on a model chosen by complexity (§4).

## 2. Version control (strict)

These are hard requirements. CI enforces several of them; the rest are on you.

- **`main` is the default branch and is protected.** All work happens on a
  branch: `feat/<slug>`, `fix/<slug>`, `chore/<slug>`, `docs/<slug>`, or the
  session-assigned `claude/<task>` branch. Create the branch before the first
  edit. Never commit to `main`/`master` directly — the ruleset in
  `.github/rulesets/main-branch-protection.json` blocks direct pushes and
  force-pushes, requires green CI, and forbids deleting `main` (apply it once via
  `scripts/setup-branch-protection.sh`).
- **Conventional Commits, always.** Format: `type(scope): subject` in the
  imperative mood, ≤ 72 chars. Allowed types: `feat`, `fix`, `docs`, `style`,
  `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`. Breaking changes
  use `type(scope)!:` and a `BREAKING CHANGE:` footer. See `VERSIONING.md`.
- **Atomic commits.** One logical change per commit. Don't mix a refactor with a
  feature. Don't bundle unrelated fixes.
- **Commit early, commit often, but only green.** Don't commit code that fails
  the build, lint, or the quick tests (§4) unless explicitly told to checkpoint WIP (and then
  mark it `wip:` and never push it to a shared branch).
- **Pushing:** always `git push -u origin <branch>`. Never force-push a shared
  branch. Never push to a branch other than the one assigned to the task without
  explicit permission.
- **No secrets, ever.** No credentials, tokens, `.env`, or private keys in the
  history. If you find one, stop and report it.
- **Authorship is the maintainer's, always.** Every commit, tag, and PR is
  authored and attributed to the human maintainer —
  **`d0sf3t <github@aradex.io>`**. Configure `git` accordingly
  (`user.name=d0sf3t`, `user.email=github@aradex.io`). **Never** add a
  `Co-Authored-By: Claude`/Anthropic trailer, a "Generated with Claude Code"
  line, or any other Claude/Anthropic attribution to a commit message, PR body,
  or the history. AI agents write on the maintainer's behalf; the maintainer is
  the sole author of record.
- **Every finished item goes through a PR without being asked:** open it, merge it
  (squash) once checks pass, delete the branch and worktree, then start the next
  item (§4).

## 3. Changelog (mandatory)

This repo follows [Keep a Changelog](https://keepachangelog.com) +
[SemVer](https://semver.org). See `CHANGELOG.md` and `VERSIONING.md`.

- **Every user-visible change updates `CHANGELOG.md`** under the `## [Unreleased]`
  section, in the correct group: `Added`, `Changed`, `Deprecated`, `Removed`,
  `Fixed`, `Security`.
- **Write the entry in the same commit as the change**, not afterward. CI
  (`changelog-check`) fails a PR that changes `src/` without touching the
  changelog. Pure-internal changes (tests, CI, docs) may use the
  `changelog: none` label / commit footer to opt out — use it honestly.
- Entries are written for humans: what changed and why it matters, not the diff.
- Releases move `Unreleased` items into a dated, versioned section and bump the
  version per SemVer (feat → minor, fix → patch, breaking → major).

## 4. Delivery standard (mandatory)

<!-- delivery-standard:begin (v3, shared text: change it in RepoTemplate first, then copy) -->
These are the owner's standing rules. Where another rule in this repository about models, git, plans or
testing disagrees, these win, unless the bindings table names it as an owner-approved exception.

### Orchestrate and dispatch by tier

The main session is the orchestrator. It splits the work, dispatches subagents, checks what comes back,
integrates it and owns the result. Give every subagent a model that fits the difficulty of its task:

| Tier | Use it for | Claude | Codex |
|------|-----------|--------|-------|
| **Top**: most expensive, use rarely | The hardest and most technical reasoning: whole-codebase direction, deep architecture, problems the middle tier could not solve | Fable. For cyber work: Mythos | Astra |
| **Middle**: the default for thinking | Most reasoning and complex work: plans, reviews, design, difficult implementation | Opus 5.6, including cyber work | Sol 6.1 or 6.2. For cyber work: Sol 6 with Daybreak enabled |
| **Floor**: cheapest | Straightforward work with low or medium reasoning: coding an approved plan, mechanical edits, bulk reading, changelog and docs | Sonnet 5.6 | Terra 6.1 or 6.2 |

- **Choose by difficulty, then by provider.** Start at the lowest tier that can do the task. Move up when
  it fails for lack of reasoning, not for lack of context. Do small jobs inline: a dispatch costs more
  than a few tool calls.
- **Use both providers.** Hand bounded work to the other one to preserve usage, and to get a different
  view of plans, implementations and findings. A review comes from the model family that did not write
  the work. The `codex-interop` skill has the launcher and the split patterns; `llm-bridge` covers other
  CLIs.
- **Brief completely.** State the goal, what to read, what is already known, the limits, the deliverable
  and how it will be accepted. Give a reviewer the artifact, not your opinion of it. Never put secrets in
  a prompt.
- **One writer per working tree.** Reviewers run read-only. Peers do not commit; the orchestrator does.
- **Treat returned work as a claim.** Check it against the code or a command before relying on it. An
  empty answer means the job did not run, even if it exited 0.
- If a provider or model is unavailable, use the same tier on the other provider and say so.
- Skills, agents and hooks from llm-utilities are installed for the user. Use them by name; never copy
  them into a repository.
- **Each project keeps a small library of its own agents and skills**, for recurring work that needs
  knowledge of that project. The `project-library` skill builds it: define the needs, research, author,
  review, finalize. Build it once the project has real code, and review it at the end of a run.

### Finish one item before starting the next

Execute, commit, open a PR, merge it, delete the branch and its worktree. Then start the next item.

- `origin/main` is the truth. Start every branch from a fresh `origin/main`, and confirm the change is
  there after merging. Bring the primary checkout up to date with a fast-forward.
- Do not let branches, worktrees or open PRs stack up. When a run ends, none of its own remain, local or
  remote.
- Before adding a worktree, count the linked ones (`git worktree list`). At 8 or more, first finish and
  remove your own completed ones. At 20, do not add another: report the list to the owner.
- Clean up only what this session created. Look before deleting, and leave other sessions' work alone.

### Defer testing to the end of the run

A **run** is everything the owner asked for in one go: steps a to f of a plan, or versions 2.1 to 2.9.

- **During the run**, use only highly targeted, narrow unit tests of the behavior that just changed. They
  must pass before a merge.
- **Everything broader waits until the last item is complete**: after step f, or after 2.9. That covers
  general unit testing, large or long suites, and release gates. Anything over 5 minutes always counts as
  long. Do not run it per push, per plan or per version.
- Testing and gates stay under about 10% of active development time. If they go over, cut or narrow them.
- **To finish the run**, the orchestrator runs the full suite and release gates on the merged `main`,
  fixes failures as new items, and repeats until they pass. The run is not done before that.
- Report a suite that has not run as not run. A version tagged mid-run is recorded as "quick checks only".

### Plan by version, not by date

- Name roadmaps and plans for the version they deliver: `v2.1.0-<slug>.md`. Dates go inside the file.
- Keep one roadmap. Regularly list all planned and underway work, give each item a patch, minor or major
  version, and order, dispatch and execute from that list. The `recalibration` skill does this pass.
  Update the roadmap in the PR that changes an item's state.
- Existing date-named files keep their names, so links still work. New ones use versions.

### Plan and review

- Work of medium complexity or higher needs a written plan before code. Small, local fixes do not.
- The other model family reviews the plan.
- **Keep every review tight and efficient**, for plans and code alike. Name what is in scope, ask only for
  problems that matter there, and prefer the simplest fix. A second round checks the fixes; it does not
  start over.
- **Two rounds of review and fix are the normal limit.** What happens next depends on what is still open:

| Open after round 2 | Do this |
|--------------------|---------|
| Nothing, or only medium or lower issues | Record each one in the living planning-deficiencies document with its severity, target version and disposition, then go ahead |
| High or critical issues in both rounds | The scope was too narrow. Widen it to the full mechanism, fix the cause, and run **one** more round |
| High or critical issues again, after the widened round | Stop reviewing. Leave that part unbuilt, bring it to the owner for manual review, and continue with work it does not affect |

- High or critical means it would break the goal, lose data, do something irreversible, or cause a security
  exposure that is real for this project's threat posture.
- If only round 2 found a high or critical issue, fix it and check that fix directly, without another
  review round. If it does not hold, treat it as the second row.
- Where an owner-approved exception sets a smaller limit, the same table applies once that limit is used up.
- **Audit planning-deficiencies at the end of the run**: fix, schedule or close every entry.

### Match security effort to the threat posture

Each project states its posture in its threat model (see the bindings). Plans and reviews follow it.

- **A. Development:** weight the work heavily toward functionality, efficiency and effectiveness.
- **B. Internal networks and trusted environments only:** never over-engineer security. It must not hamper
  or slow the work.
- **C. Public-facing**, such as app store apps and public websites: consider the proper risks and the
  security they call for in context.

Do not build controls for a public application into a tool that never leaves a trusted network. A finding
that depends on an attacker the threat model rules out is not a finding.

### Keep documentation and the dashboard current

- README, help and usage docs change in the same PR as the behavior they describe.
- Audit documentation regularly, at least at the end of a run: update it, or move it to an archive.
- Projects of medium size or larger keep a knowledge graph (`graphify` skill). Query it before broad
  searches, and rebuild it after structural changes.
- The **decision dashboard** holds questions for the owner, the version roadmap, and graphs of the
  project's core logic and mechanisms for review. Post a question there instead of guessing, continue with
  work it does not affect, and read the answers before starting anything that depends on them.
- These rules come from RepoTemplate. The project's `template-sync` skill brings in updates without
  overwriting project-specific instructions.
<!-- delivery-standard:end -->

### Bindings for this repository

| Rule | Here |
|------|------|
| Roadmap | `docs/ROADMAP.md` (authoritative); the dashboard shows the same releases |
| Plans | `docs/plans/vX.Y.Z-<slug>.md`, from `docs/plans/TEMPLATE.md` |
| Plan review | `scripts/codex-review.sh <plan>`; add `REVIEW_CYBER=1` for security work. It appends `## Appendix: Plan Review` and refuses a third round unless `REVIEW_WIDEN=1` asks for the widened one |
| Planning deficiencies | `docs/planning-deficiencies.md` |
| Quick tests / full suite | `scripts/test.sh` / `scripts/test.sh full` |
| Threat model | `docs/THREAT-MODEL.md`: fill it in when the project starts |
| Dashboard | `scripts/decision-dashboard.sh`, pinned by `scripts/decision-dashboard.lock` |
| Knowledge graph | `graphify-out/` (git-ignored, rebuilt locally) |
| Model IDs and launch commands | `docs/guide/model-dispatch.md` |
| Project library | `docs/PROJECT-LIBRARY.md`: not built. The template has no project of its own; a project made from it builds one |
| Template sync | This is the template. In a project made from it, put the template commit it was last synced with here |
| Owner-approved exceptions | none |

**How plan reviews are produced.** Always one-shot and read-only: `codex exec`, never an
interactive session, a Codex MCP server or an IDE integration. The reviewer edits nothing;
the script appends its text to the plan, and both are committed together. If Codex is
missing (exit 3), set `REVIEW_FALLBACK_CMD` or use the `plan-reviewer` agent. Never
fabricate a review. If Codex wrote the plan, `plan-reviewer` reviews it.

## 5. Repository layout

| Path             | Purpose                                                         |
|------------------|----------------------------------------------------------------|
| `src/`           | Application/library source. The product.                       |
| `tests/`         | Automated tests. Mirror `src/` structure.                      |
| `docs/`          | Human docs: architecture, ADRs, plans.                         |
| `docs/ROADMAP.md` | All planned and underway work, by version.                    |
| `docs/plans/`    | Implementation plans + their review appendices.                |
| `docs/planning-deficiencies.md` | Medium and lower findings deferred after review. |
| `docs/PROJECT-LIBRARY.md` | The project's own agents and skills: needs, index, sources. |
| `docs/THREAT-MODEL.md` | Security posture: how much security work, and which. |
| `.agents/skills/` | Project skills for Codex and Claude (linked from `.claude/skills/`). |
| `docs/adr/`      | Architecture Decision Records (one decision per file).         |
| `scripts/`       | Dev/CI automation. Executable, POSIX-friendly.                 |
| `offline/`       | **Git-ignored.** Local scratch, experiments, large/private data. Never relied on by code or CI. |
| `.claude/`       | Agents, slash commands, and shared settings for this repo.     |
| `.github/`       | CI/CD workflows, issue/PR templates, CODEOWNERS.               |

## 6. Definition of done

A task is done only when **all** hold:

- [ ] Code builds and lint passes.
- [ ] Tests written/updated for the change, and the quick tests **pass**.
- [ ] `CHANGELOG.md` updated (or honest `changelog: none`).
- [ ] Medium or larger work: a version-named plan with a review appendix; open
      findings resolved or recorded in `docs/planning-deficiencies.md`.
- [ ] Docs/ADR, roadmap and dashboard updated if this change affects them.
- [ ] No secrets, no stray files, `offline/` not referenced.
- [ ] Conventional, atomic commits; PR merged into `main`; branch and worktree gone.
- [ ] Commits/PRs attributed to the maintainer (`d0sf3t <github@aradex.io>`); no
      Claude/Anthropic co-author or "Generated with" attribution anywhere.

A **run** is done only when, in addition:

- [ ] `scripts/test.sh full` and any release gates pass on the merged `main`; the
      roadmap records the commit they ran on.
- [ ] `docs/planning-deficiencies.md` is audited, and docs are updated or archived.
- [ ] None of the run's branches, worktrees or PRs remain.

## 7. Commands

Wrapper scripts keep CI and humans in sync. Implement them per project; agents
call these, not raw tool invocations.

| Command                         | Does                                  |
|---------------------------------|---------------------------------------|
| `scripts/bootstrap.sh`          | Install deps / set up the environment |
| `scripts/test.sh`               | Quick tests, used during a run        |
| `scripts/test.sh full`          | Full suite, once at the end of a run  |
| `scripts/lint.sh`               | Lint + format check                   |
| `scripts/codex-review.sh PLAN`  | Codex review of a plan → appendix     |
| `scripts/decision-dashboard.sh` | Fetch and run the decision dashboard  |
| `scripts/check-changelog.sh`    | Verify changelog was updated          |

## 8. Memory (claude-mem)

Durable memory lives in the **claude-mem** database, not in `MEMORY.md` or ad-hoc
notes files. Query it when you need it instead of loading everything up front.
Automatic capture of every tool call is off, so the store holds only what someone
saved on purpose. Keep it that way.

- **Read before non-trivial work.** Use the claude-mem MCP tools in three steps:
  `search` (a compact index of IDs) → `timeline` (context around a hit) →
  `get_observations` (full text, only for the IDs you need). If the tools are
  deferred, load them first (ToolSearch `claude-mem`).
- **Save what is worth keeping:** owner decisions and directives, non-obvious
  gotchas, measured facts about the environment, and state that code, git, docs
  and the changelog do not already record. One fact per memory, dated
  (`08NOV2026`), with a **Why:** and a **How to apply:** line.
- **Never save** secrets, credentials or tokens (the store is plain text), or
  anything the repo already records.
- **How to save.** The MCP server has no write tool, so use the worker's HTTP API:

  ```bash
  PORT=$(jq -r '.CLAUDE_MEM_WORKER_PORT // "37777"' ~/.claude-mem/settings.json)
  jq -n --arg t "<title, at most 60 chars>" \
        --arg x "<the fact, dated. Why: … How to apply: …>" \
        --arg p "<repo name>" '{title:$t,text:$x,project:$p}' |
    curl -s -X POST "http://127.0.0.1:$PORT/api/memory/save" \
         -H 'Content-Type: application/json' -d @-
  ```

  A successful save answers `"Memory saved as observation #<id>"`.
- **Correcting a memory.** There is no update or delete. Save a new memory that
  names the old `#<id>` and says what changed and which one wins.
- If claude-mem is not installed or the worker does not answer, say so and ask
  the maintainer where to record the item. Do not start a parallel notes file.

## 9. References (read on demand)

- `AGENTS.md` — tool-neutral version of these rules.
- `VERSIONING.md` — Conventional Commits + SemVer + release process in detail.
- `CONTRIBUTING.md` — human contributor guide.
- `docs/` — the wiki; low-level reference for every mechanism. Start at
  `docs/README.md`, then `docs/guide/` (model dispatch, plan review, decision
  dashboard, version control, CI/CD, branch protection, scripts, agents).
- `docs/architecture/overview.md` — system map (yours to fill in).
- `docs/adr/` — why decisions were made.
