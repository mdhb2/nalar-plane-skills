---
name: np-status
description: Moves task status evidence-gated against the project's real states — valid moves with evidence only, never invented names. Triggers when a condition change must be reflected in task status.
---

## Trigger

- A condition change that must be reflected in task status.

## Prerequisites

- Work item UUID/identifier resolved via `np-project-context`.
- Evidence supplied by the caller (test output ref + acceptance-criteria verdict).

## Procedure

1. Resolve real state ids: prefer the session-cached `state list` (or `.nalarplane/index/tasks.json` state fields); call `state list` with `project_id` only on cache miss or after an HTTP 400 rejection — never invent state names, and never re-list per status move within one workflow.
2. Move only with evidence: Done-path (`completed` group) requires a verification pass (acceptance criteria met + green tests); otherwise refuse with the reason.
3. `workitem update` state to the resolved id; cheap read-back = ONE `retrieve` on the returned object (no second `list`). When the server rejects a listed state (HTTP 400 on `update`), do NOT retry blindly: verify the rejection on a second item, then refuse with the reason, record the limitation, and finish on the closest working state (e.g. `In Progress`) with the HANDOFF as completion evidence — report both.

## Output

- Status transition (old → new state) + evidence ref, or refusal with reason.

## Rules

- Status follows the project's actual configuration — never fixed/assumed names.
- Status is not ownership/lock.
- Status and verification policies owned by `np-standards`.

## References

- `../np-standards/SKILL.md` — status + verification policy.
- `../np-plane-read/SKILL.md` — current state reads.
- `../np-plane-write/SKILL.md` — update + read-back.
- `../../docs/mcp-capability-matrix.md` — verified MCP ops.
