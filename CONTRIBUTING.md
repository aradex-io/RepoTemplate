# Contributing

Thanks for contributing. This repo holds humans and AI agents to the same bar.
The full operating contract is in [`CLAUDE.md`](./CLAUDE.md); this is the short
version for people.

## Workflow

1. **Branch.** Never commit to `main`/`master`. Use `feat/…`, `fix/…`,
   `docs/…`, `chore/…`.
2. **Plan medium or larger work.** Write `docs/plans/vX.Y.Z-<slug>.md` and run
   `scripts/codex-review.sh <plan>` to attach a review before you build. Two rounds
   normally; `CLAUDE.md` §4 says what happens to what is left.
3. **Build surgically.** Smallest change that works; match existing style; no
   drive-by refactors.
4. **Test.** `scripts/lint.sh` and the quick `scripts/test.sh` must pass. The full
   suite runs once, at the end of a run of items.
5. **Changelog.** Add an entry under `## [Unreleased]` in `CHANGELOG.md` in the
   same commit (or use a `changelog: none` footer for internal-only changes).
6. **Commit.** [Conventional Commits](./VERSIONING.md), atomic.
7. **Open a PR, merge it, delete the branch.** Finish one item before starting the
   next.

## Setup

```bash
./scripts/bootstrap.sh   # install deps
./scripts/test.sh        # quick tests; add "full" for everything
./scripts/lint.sh        # lint + format check
```

## Project layout

See `CLAUDE.md` §5. In short: `src/` code, `tests/` tests, `docs/` docs & plans,
`scripts/` automation, `offline/` is git-ignored local scratch.
