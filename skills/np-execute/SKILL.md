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
4. Auto-`In Progress`: immediately after code+test completes, move this Subtask to `In Progress` via `np-status` (automatic — no user confirmation; evidence = implementation result ref) + cheap read-back. Do this BEFORE LOG/HANDOFF so the status reflects real condition even if later steps stall.
5. LOG always: record via `np-log` (decision/error/solution/test evidence; important events only, never per-tool-call) + Parent link-only mirror (`Kind: mirror`, Subtask identifier + Subtask LOG comment id — never body copy) + cheap read-backs. Then create/update `#HANDOFF` via `np-handoff` (update if a current HANDOFF comment exists per the step-1 partition, else create) with cheap read-back (ONE `retrieve`). After success update `.nalarplane/index/tasks.json` for this Subtask.
6. Ask-before-`Done`: NEVER auto-move to `Done`. Run `np-verify` (pre-Done verdict); on lolos end the run at `In Progress` and ask the user for explicit `Done` confirmation with a 👉 CTA block per `np-standards` § Output CTA Convention. Move to `Done` ONLY after the user confirms for this task, or on a prior explicit auto-`Done` instruction from the user for this task/run — auto-`Done` still requires verification evidence, else refuse, stay at `In Progress`, and inform the user why + what evidence is missing.
7. Report evidence (test output ref) + `In Progress` confirmation + `#LOG`/`#HANDOFF`/mirror locations + status state + `mcp_calls=N` (count every Plane MCP call this run — P2 instrumentation target).
## Procedure Mode A (Parent Task — ordered sweep)

1. Read Parent + ALL active Subtasks with ONE `workitem list --pql 'stateGroup IN activeStates()'` (default; full list ONLY on explicit user scope — finished-Subtask states come from HANDOFF/index/`retrieve_by_identifier`, never a second list) (paginated, filter `parent` client-side — PQL has no `parent` field, matrix § Forbidden); partition ONE Parent `comment list` for `#PRD`/`#HANDOFF` in memory.
2. Build dependency order from SRS dependency lines via `np-planning` (topological).
3. AGGREGATED SWEEP (P1): execute each Subtask's code+test per Mode B steps 2–4 sequentially in dependency order (NEVER parallel); per Subtask record immediately: auto-`In Progress` via `np-status` + ONE LOG-mini (`comment create` + cheap read-back, evidence ref only) + ONE link-only Parent mirror (`Kind: mirror` — Subtask identifier + Subtask LOG comment id, never body copy) + index update. Defer per-Subtask HANDOFF + `Done` moves — do NOT repeat Mode B steps 5–6 per Subtask.
4. On blocker stop and record blocker in Parent `#HANDOFF` (create/update + cheap read-back); do not skip the blocked Subtask.
5. Finalize ONCE: ONE Parent `#HANDOFF` aggregate (per-Subtask evidence table + status summary per `parent-handoff-template.md`, links point at Subtask LOG comments via the mirrors), then ask-before-`Done`: run `np-verify` per Subtask, keep all finished Subtasks at `In Progress`, and ask the user for explicit `Done` confirmation per Subtask (one 👉 CTA line each) — `Done` moves ONLY after per-task user confirmation or a prior explicit auto-`Done` instruction (evidence still mandatory, else refuse + inform). Final report = per-Subtask evidence table (`In Progress` states) + Parent `#HANDOFF` + mirror locations + pending-`Done` CTA list + `mcp_calls=N` total.

- Mode B: scoped code change + quoted test evidence + auto-`In Progress` confirmation + `#LOG` (+ Parent mirror)/`#HANDOFF` locations + pending-`Done` 👉 CTA when `np-verify` passes.
- Mode A: per-Subtask evidence table (all at `In Progress`) + per-Subtask LOG + Parent mirror links + Parent `#HANDOFF` + pending-`Done` 👉 CTA list.
- Blocker report (what, where, next action) when stopped early.

## Rules

- Status `In Progress` is NOT ownership/lock; Plane is NOT a locking system.
- NO automatic parallel execution; Mode A runs Subtasks sequentially in dependency order.
- NO Done without verification evidence (implementation result + test result).
- NO success claim before MCP confirm + read-back; never treat `pending/` as stored.
- Delete/archive only with user approval.
- `type_id`/`page`/`intake` writes forbidden (matrix: unsupported/untested); `Cycle`/`Module` assignment only via `np-planning` + matrix-verified ops.
- Done-path (either mode) NEVER fires without explicit per-task user confirmation, except on a prior explicit auto-`Done` instruction for that task/run — and auto-`Done` without verification evidence is refused (stay `In Progress`, inform the user).
- Every Done-path close writes ONE #LOG done-summary via `np-log`/`np-status` (how done + rollup + evidence) — no silent Done; Subtask summaries get a Parent mirror, Parent closes roll up per-Subtask links.
- Every output that waits on the user MUST end with a 👉 CTA block per `np-standards` § Output CTA Convention (Kenapa/Apa/Bagaimana/Aksi).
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
