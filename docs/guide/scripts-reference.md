# Scripts reference

Everything in [`scripts/`](../../scripts) is the seam between humans, agents, and
CI — they all call these wrappers, never raw tools. Scripts are POSIX-friendly
Bash, `set -euo pipefail`, and executable (`chmod +x scripts/*.sh`).

## `bootstrap.sh`

Set up the dev environment. **Stub** — detects the manifest (`package.json`,
`pyproject.toml`, `go.mod`) and prints the install command; replace the body with
your real setup. Idempotent so it's safe from CI and the SessionStart hook.

It also fetches the pinned decision dashboard and only warns if it cannot.

- **Args:** none. **Env:** those of `decision-dashboard.sh`. **Exit:** `0`.

## `test.sh [quick|full]`

`quick` (default) is for use during a run and on every PR; `full` runs once, after the
last item. Both run `tests/scripts/run.sh`, which checks these scripts. For your own code
it is a **stub** that dispatches by stack: npm `test:quick`, pytest `-m "not slow"` and
`go test -short` for quick.

- **Exit:** `2` for an unknown mode; otherwise non-zero on any failure — CI and agents rely on this. Wire it to your
  real runner before trusting CI.

## `lint.sh`

Lint + format check. **Stub** that dispatches by stack and otherwise exits `0`.

- **Exit:** non-zero on any violation.

> ⚠️ `bootstrap.sh`, `test.sh`, and `lint.sh` **check nothing of your own code and exit 0**
> until you wire them up, so CI is green out of the box.

## `codex-review.sh <plan.md>`

Review a plan and append `## Appendix: Plan Review`. Full detail in
[plan review](./plan-review.md).

- **Args:** path to a plan markdown file (required).
- **Env:** `CODEX_REVIEW_MODEL`, `CODEX_REVIEW_EFFORT`, `REVIEW_CYBER`, `REVIEW_WIDEN`, `REVIEW_BACKEND`, `REVIEW_FALLBACK_CMD`.
- **Exit:** `0` ok · `1` missing/empty · `2` usage · `3` no reviewer · `4` no rounds left · `127` backend binary missing.

## `decision-dashboard.sh <command>`

Fetch the pinned decision dashboard and run it against this repository. Full detail in
[decision dashboard](./decision-dashboard.md).

- **Commands:** `fetch`, `path`, or the tool's own `init`, `serve`, `check`, `rfi-add`.
- **Env:** `DECISION_DASHBOARD_SOURCE`, `DECISION_DASHBOARD_HOME`.
- **Exit:** the tool's own · `2` usage or bad lock · `3` unavailable · `127` no git or Python 3.10+.

## `check-changelog.sh [base-ref]`

Fail if watched source changed without a `CHANGELOG.md` update. Full logic in
[version control & changelog](./version-control-and-changelog.md#check-changelogsh-internals).

- **Args:** base ref (default `origin/main`).
- **Env:** `CHANGELOG_SKIP=true` to skip; honors `changelog: none` commit footers.
- **Watched paths:** `src/`, `scripts/`, `.github/workflows/`.
- **Exit:** `0` ok/skipped · `1` source changed without a changelog entry.

## `setup-branch-protection.sh [owner/repo]`

Set `main` as default and apply the ruleset via `gh`. Full detail in
[branch protection](./branch-protection.md).

- **Args:** `owner/repo` (default: current repo via `gh`).
- **Requires:** `gh` with admin. **Exit:** `0` ok · `1` ruleset file missing · `127` no `gh`.

## `publish-wiki.sh [owner/repo]`

Publish this `docs/` wiki to the repository's **GitHub Wiki** (a separate
`OWNER/REPO.wiki.git` repo). Regenerates the wiki pages from `docs/` via
`scripts/lib/wiki_render.py` — flat page names, links rewritten (intra-wiki links
to page slugs, repo-file links to `blob/<branch>` URLs), plus `_Sidebar.md` and
`_Footer.md` — then commits and pushes. `docs/` stays the single source of truth;
nothing is duplicated in the code repo.

- **Args:** `owner/repo` (default: inferred from `origin`).
- **Env:** `WIKI_REMOTE` (SSH/alt URL), `WIKI_LINK_BRANCH` (default `main`),
  `DRY_RUN=1` (build pages, skip push).
- **Prereqs:** the wiki must be initialized once via the GitHub UI; git auth that
  can push to the wiki.
- **Exit:** `0` ok / up to date · `1` wiki not clonable · `2` can't resolve repo.

## Conventions for new scripts

- Put automation here and call it from CI — keep CI YAML thin.
- `set -euo pipefail`; clear usage on bad args; meaningful exit codes.
- Print progress to **stderr** so stdout stays usable for piping.
