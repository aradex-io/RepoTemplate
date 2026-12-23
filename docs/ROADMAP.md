# Roadmap

All planned and underway work, by version. This file is authoritative; the decision dashboard shows the
same releases. Update both in the PR that changes an item's state.

Every item has a version: **patch** for fixes, **minor** for backward-compatible features, **major** for
breaking changes. Work with no version yet goes under "Unassigned" until the next inventory.

**Last inventory:** 2026-12-23

| Version | Item | Plan | State |
|---------|------|------|-------|
| v0.2.0 | Delivery standard and decision-dashboard dependency | [plan](./plans/v0.2.0-delivery-standard.md) | Built, not released |
| v0.3.0 | Review escalation, threat model and `template-sync` skill | [plan](./plans/v0.3.0-review-escalation-threat-model-sync.md) | Built, not released |
| v0.4.0 | Project-specific agents and skills: the `project-library` skill | [plan](./plans/v0.4.0-project-library.md) | Built, not released |

States: Planned, In progress, Built (merged, not released), Released, Dropped.

## Unassigned

None.

## Runs

A run is a set of items delivered together. The full suite runs once, after the last one.

| Run | Items | Full suite: commit and result | Deficiencies audited |
|-----|-------|-------------------------------|----------------------|
| 22 Dec 2026 | v0.3.0, plus its rollout to the seven projects | `84dce6c`: `scripts/test.sh full` passed (27 checks) | Yes, no entries |
| 23 Dec 2026 | v0.4.0 | `b0d37e6`: `scripts/test.sh full` passed (30 checks) | Yes, no entries |
| 23 Dec 2026 | Delivery standard v3, dashboard pin and project libraries in the seven projects | Not run in the projects: instructions and docs only. RepoTemplate: `scripts/test.sh full` on the final commit | Yes, no entries |
