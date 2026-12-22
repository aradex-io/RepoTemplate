---
description: Cut a SemVer release from the Unreleased changelog section
argument-hint: <major|minor|patch> (optional; otherwise infer from entries)
---

Prepare a release.

Check `docs/ROADMAP.md` first. If this version ends a run, `scripts/test.sh full` must
pass on `main` and `docs/planning-deficiencies.md` must be audited. If it is cut mid-run,
do not run the full suite; record the version as "quick checks only" in the roadmap.

1. Read `## [Unreleased]` in `CHANGELOG.md`. Infer the SemVer bump
   ($ARGUMENTS if given, else: breaking→major, feat→minor, fix→patch).
2. Move Unreleased entries into `## [x.y.z] - <today>`; reset Unreleased to empty
   groups; update link references at the bottom.
3. Mark the items Released in `docs/ROADMAP.md` and on the dashboard. Commit
   `chore(release): vX.Y.Z` on a branch, and merge it through a PR.
4. Tell me the exact `git tag vX.Y.Z && git push origin vX.Y.Z` to run (the
   Release workflow publishes notes from the changelog). Don't tag without my OK.
