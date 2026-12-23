# Documentation

The wiki for this repository. The top-level `README.md` is the overview; this is
the **low-level reference** for how every mechanism works and how to operate it.

## Map

| Area | Page | Covers |
|------|------|--------|
| **Plan review** | [`guide/plan-review.md`](./guide/plan-review.md) | The review gate end to end: `codex exec` invocation, backend resolution, env vars, exit codes, the appendix format, and the reviewing agents. |
| **Version control & changelog** | [`guide/version-control-and-changelog.md`](./guide/version-control-and-changelog.md) | Branch model, Conventional Commits, atomic commits, the changelog contract and `check-changelog.sh` internals. |
| **CI/CD & releases** | [`guide/ci-cd-and-releases.md`](./guide/ci-cd-and-releases.md) | Every workflow job by job, triggers, required checks, and the tag-driven release + notes extraction. |
| **Branch protection** | [`guide/branch-protection.md`](./guide/branch-protection.md) | The ruleset rule by rule, how to apply it (`gh` or UI), and how to tune it. |
| **Model dispatch** | [`guide/model-dispatch.md`](./guide/model-dispatch.md) | Exact model names per tier, how to launch them, how to split work between providers, the brief format. |
| **Decision dashboard** | [`guide/decision-dashboard.md`](./guide/decision-dashboard.md) | Setup, which files hold what, and how the pinned dependency is fetched, upgraded and rolled back. |
| **Scripts** | [`guide/scripts-reference.md`](./guide/scripts-reference.md) | Each script's contract: arguments, env vars, exit codes, behavior. |
| **Agents & commands** | [`guide/agents-and-commands.md`](./guide/agents-and-commands.md) | The `.claude/` agents and slash commands, their tools, and how they chain. |

## Other docs

- [`architecture/overview.md`](./architecture/overview.md) — **your** system map.
  A stub to fill in for the project you build on this template.
- [`ROADMAP.md`](./ROADMAP.md) — all planned and underway work, by version.
- [`planning-deficiencies.md`](./planning-deficiencies.md) — medium and lower findings deferred after review.
- [`THREAT-MODEL.md`](./THREAT-MODEL.md) — this project's security posture, which sets how much security work it gets.
- [`PROJECT-LIBRARY.md`](./PROJECT-LIBRARY.md) — this project's own agents and skills.
- [`adr/`](./adr) — Architecture Decision Records, one decision per file. Start
  from [`adr/0001-record-architecture-decisions.md`](./adr/0001-record-architecture-decisions.md).
- [`plans/`](./plans) — implementation plans and their review appendices. Use
  [`plans/TEMPLATE.md`](./plans/TEMPLATE.md).

## Conventions for these docs

- One concern per page; link rather than duplicate.
- Show the real command, real flag, real exit code — this is the low-level layer,
  so prefer precision over prose.
- `guide/` documents the **template tooling** (safe to keep as-is). `architecture/`
  and `adr/` are about **your** project (you own them).
