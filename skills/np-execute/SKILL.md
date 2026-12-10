---
name: np-execute
description: Implements a Plane Parent Task or a single Subtask evidence-based with tests, LOG, HANDOFF and status updates; triggers when the user asks to implement a Subtask or Parent that already has SRS.
---

## Trigger

- User asks to implement a Subtask that already has `#INTENT` + `#SRS` (Mode B).
- User asks to implement a Parent Task whose Subtasks already have SRS (Mode A).
- Without current `#INTENT` + `#SRS` (or `#PRD` for Parent-level work), stop and say what is missing.

## Prerequisites

- Subtask (Mode B) or Parent + Subtasks (Mode A) resolved via `np-project-context` + `np-plane-read`.
- SRS read and understood; test command known from SRS or repo conventions.
- Read `docs/mcp-capability-matrix.md`; use only verified MCP ops.

## Procedure Mode B (single Subtask — default)

1. Read Parent (`workitem retrieve`), Subtask (`retrieve`/`retrieve_by_identifier`), current `#INTENT`, `#SRS` (or `#PRD` for Parent-level work), latest `#HANDOFF` (resume point) via `workitem_comment list` + selective `retrieve`.
2. Inspect source code named by SRS; implement ONLY SRS scope; on scope gap stop and ask (never expand silently).
3. Run the relevant test command(s) named by SRS/repo (e.g. `bash tests/validation/check-skills.sh` for skill repos or repo's own suite for code); capture pass/fail output as evidence.
4. On success: record evidence via `np-log` (decision/error/solution/test evidence; important events only, never per-tool-call), then create/update `#HANDOFF` via `np-handoff` (update if a current HANDOFF comment exists, else create).
5. Status via `np-status` (evidence-gated; Done-path requires a verification pass per `np-verify`); never invent state names.
6. Report evidence (test output ref) + HANDOFF location + status transition.

## Procedure Mode A (Parent Task — ordered sweep)

1. Read Parent + ALL Subtasks (`workitem list` + filter `parent` == Parent UUID, paginate via `cursor`).
2. Build dependency order from SRS dependency lines via `np-planning` (topological).
3. Execute each Subtask by repeating Mode B sequentially in order (NEVER parallel); verify each before advancing.
4. On blocker stop and record blocker in Parent `#HANDOFF` (create/update + read-back); do not skip the blocked Subtask.
5. Final report = per-Subtask evidence table + Parent HANDOFF location + status summary.

## Output

- Mode B: scoped code change + quoted test evidence + `#LOG`/`#HANDOFF` locations + status transition.
- Mode A: per-Subtask evidence table + Parent `#HANDOFF` + status summary.
- Blocker report (what, where, next action) when stopped early.

## Rules

- Status `In Progress` is NOT ownership/lock; Plane is NOT a locking system.
- NO automatic parallel execution; Mode A runs Subtasks sequentially in dependency order.
- NO Done without verification evidence (implementation result + test result).
- NO success claim before MCP confirm + read-back; never treat `pending/` as stored.
- Delete/archive only with user approval.
- `type_id`/`page`/`intake` writes forbidden (matrix: unsupported/untested); `Cycle`/`Module` assignment only via `np-planning` + matrix-verified ops.
- Rich-text HTML only; marker format and verification policy owned by `np-standards`.
- On any MCP failure report `op + args + current state` explicitly.

## References

- `../np-project-context/SKILL.md` — project resolution and validation.
- `../np-plane-read/SKILL.md` — Parent/Subtask/INTENT/SRS/HANDOFF reads.
- `../np-plane-write/SKILL.md` — LOG/HANDOFF create/update + read-back mechanics.
- `../np-handoff/SKILL.md` — HANDOFF create/update + Parent aggregate.
- `../np-log/SKILL.md` — LOG record + relevant reads.
- `../np-status/SKILL.md` — evidence-gated status moves.
- `../np-verify/SKILL.md` — pre-Done verdict (no writes).
- `../np-planning/SKILL.md` — Mode A ordering.
