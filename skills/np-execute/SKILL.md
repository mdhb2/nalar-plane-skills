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

1. BATCH-READ (P1): run Parent `retrieve`, Subtask `retrieve`/`retrieve_by_identifier`, and the Subtask `comment list` (`per_page: 50`) CONCURRENTLY (independent reads — measured 3.3× faster than serial); partition the single `comment list` in memory for current `#INTENT`, `#SRS` (or `#PRD` for Parent-level work), and latest `#HANDOFF` (resume point) — NEVER one `comment list` per marker. Reuse the session-cached `state list`.
2. Inspect source code named by SRS; implement ONLY SRS scope; on scope gap stop and ask (never expand silently).
3. Run the relevant test command(s) named by SRS/repo (e.g. `bash tests/validation/check-skills.sh` for skill repos or repo's own suite for code); capture pass/fail output as evidence.
4. On success: record evidence via `np-log` (decision/error/solution/test evidence; important events only, never per-tool-call), then create/update `#HANDOFF` via `np-handoff` (update if a current HANDOFF comment exists per the step-1 partition, else create) with cheap read-back (ONE `retrieve`). After success update `.nalarplane/index/tasks.json` for this Subtask.
5. Status via `np-status` (evidence-gated; Done-path requires a verification pass per `np-verify`); session-cached state ids, cheap read-back; never invent state names.
6. Report evidence (test output ref) + HANDOFF location + status transition + `mcp_calls=N` (count every Plane MCP call this run — P2 instrumentation target).

## Procedure Mode A (Parent Task — ordered sweep)

1. Read Parent + ALL Subtasks with ONE `workitem list` (paginated, filter `parent` client-side — PQL has no `parent` field, matrix § Forbidden); partition ONE Parent `comment list` for `#PRD`/`#HANDOFF` in memory.
2. Build dependency order from SRS dependency lines via `np-planning` (topological).
3. AGGREGATED SWEEP (P1): execute each Subtask's code+test per Mode B steps 2–3 sequentially in order (NEVER parallel); per Subtask record ONLY a LOG-mini line (one `comment create` + cheap read-back, evidence ref only). Defer per-Subtask HANDOFF + status moves — do NOT repeat Mode B steps 4–5 per Subtask.
4. On blocker stop and record blocker in Parent `#HANDOFF` (create/update + cheap read-back); do not skip the blocked Subtask.
5. Finalize ONCE: ONE Parent `#HANDOFF` aggregate (per-Subtask evidence table + status summary per `parent-handoff-template.md`), then ONE status sweep (only Subtasks whose state actually changed, session-cached ids). Final report = per-Subtask evidence table + Parent HANDOFF location + status summary + `mcp_calls=N` total.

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
