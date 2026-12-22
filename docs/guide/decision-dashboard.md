# Decision dashboard

A small local web page for things the owner needs to see or decide: open questions, the version roadmap,
and graphs of how the project works. It is a separate tool, pulled in as a pinned dependency.

## Set up a repository

```bash
scripts/decision-dashboard.sh init . --name <project> --port <free port>
scripts/decision-dashboard.sh serve        # http://127.0.0.1:<port>
```

Run `init` once per repository and commit what it creates. It refuses to overwrite existing files. It is
not done in the template because the name and port must differ in each project.

| File | Holds | Who edits it |
|------|-------|--------------|
| `dashboard.json` | Project name and port | You |
| `docs/rfi/rfi-queue.json` | Questions for the owner | Agents, through `rfi-add` |
| `docs/rfi/rfi-answers.json` | The owner's answers | Only the dashboard |
| `docs/reviews/verdicts.json` | Approvals and change requests | Only the dashboard |
| `docs/dashboards/*.json` | Phases, items, releases | Agents |
| `docs/graphs/` | Graphs of core logic and mechanisms | Agents |

## Use it

- **Ask the owner:** write one JSON question and run `scripts/decision-dashboard.sh rfi-add <file>`. Use
  plain language, give background, a recommendation and an alternative. Continue with unaffected work.
- **Read answers** in `docs/rfi/rfi-answers.json` before starting work they could affect.
- **Show the roadmap:** copy the releases in `docs/ROADMAP.md` into `roadmap.releases`, in the same PR.
  The Markdown file wins if they differ.
- **Before committing:** run `scripts/decision-dashboard.sh check`.

The tool's own docs have the full formats: `docs/CONVENTIONS.md` and `docs/RELEASE-PLANNING-2026-12-19.md`
under the directory printed by `scripts/decision-dashboard.sh path`.

## How the dependency works

`scripts/decision-dashboard.lock` names a source and one exact commit. The script clones that commit into
`.tools/decision-dashboard/<commit>` (git-ignored) and runs it. `scripts/bootstrap.sh` fetches it too, and
only warns if it cannot.

- **The default source is a private GitHub repository**, `jeremylaratro/decision-dashboard`. The machine
  needs Git access to it: run `gh auth setup-git` once, or give CI a read-only token for that repository.
  Without access, set `DECISION_DASHBOARD_SOURCE` to another clone that contains the pinned commit.
- **`DECISION_DASHBOARD_HOME`** uses an existing checkout. It must be clean and at the pinned commit.
- **To upgrade:** change `ref` to the new full commit, run `check`, restart a running server, and commit
  the lock file. To roll back, restore the old `ref` and restart. Questions and answers are not affected.

Exit codes: the tool's own, or `2` bad usage or lock file, `3` dependency unavailable, `127` git or
Python 3.10+ missing.
