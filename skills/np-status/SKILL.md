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
2. Auto-`In Progress`: after implementation/coding work completes, move to `In Progress` automatically — no user confirmation needed (evidence = implementation result ref).
3. Ask-before-`Done`: Done-path (`completed` group) requires BOTH a verification pass (acceptance criteria met + green tests) AND explicit user confirmation for that task — EXCEPT on a prior explicit auto-`Done` instruction from the user for that task/run. Auto-`Done` without evidence is refused: stay at `In Progress` and inform the user why + what evidence is missing.
4. `workitem update` state to the resolved id; cheap read-back = ONE `retrieve` on the returned object (no second `list`). When the server rejects a listed state (HTTP 400 on `update`), do NOT retry blindly: verify the rejection on a second item, then refuse with the reason, record the limitation, and finish on the closest working state (e.g. `In Progress`) with the HANDOFF as completion evidence — report both.
5. Done-LOG (REQUIRED on every Done-path close): after the step-4 update attempt, write ONE #LOG done-summary via `np-log` (reuse the partitioned `comment list`, no fresh list) citing the terminal state — Done, or the closest working state + rejection reason when the server refuses. The LOG + HANDOFF stand as completion evidence when the state move itself is refused.

## Output

- Status transition (old → new state) + evidence ref, or refusal with reason.
- When a user confirmation is pending (Done-path), end with a 👉 CTA block per `np-standards` § Output CTA Convention (Kenapa/Apa/Bagaimana/Aksi).

## Rules

- Status follows the project's actual configuration — never fixed/assumed names.
- Status is not ownership/lock.
- Status and verification policies owned by `np-standards`.
- Auto-`Done` only on a prior explicit user instruction for that task/run PLUS verification evidence; otherwise ask first.

## References

- `../np-standards/SKILL.md` — status + verification policy.
- `../np-plane-read/SKILL.md` — current state reads.
- `../np-plane-write/SKILL.md` — update + read-back.
- `../../docs/mcp-capability-matrix.md` — verified MCP ops.
