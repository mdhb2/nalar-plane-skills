---
name: np-slice
description: Splits an approved Parent Task PRD into atomic testable Subtasks each with Description, INTENT and SRS traceable to the PRD; triggers when a Parent Task carries current #INTENT and #PRD.
---

## Trigger

- Parent Task carries current `#INTENT` and `#PRD` comments and user asks to split it.
- User asks to break approved requirements into implementable Subtasks.
- Without current `#INTENT` + `#PRD`, stop and say what is missing.

## Prerequisites

- Parent UUID/identifier + current `#INTENT` + current `#PRD` (newest comment per marker).
- Active project resolved via `np-project-context`.
- Read `docs/mcp-capability-matrix.md`; use only verified MCP ops.

## Procedure

1. Inputs required: Parent UUID/identifier + current `#INTENT` + current `#PRD` (newest comment per marker via ONE `workitem_comment list`, partitioned in memory); if any missing/stale, stop and say what is missing.
2. `workitem retrieve` Parent + read technical context (source files only as needed for sizing; no code changes). Run the Parent `retrieve` and the Parent `comment list` CONCURRENTLY (independent reads — measured 3.3× faster than serial).
3. Group PRD functional requirements into requirement groups IN PRD APPEARANCE ORDER (group 1 = first FR in the PRD, group 2 = second, ...); list dependencies between groups as `blocks/blocked-by` pairs; order groups topologically via `np-planning` STABLY — dependency paths move groups, everything else keeps PRD order. The resulting order is execution order AND creation order — freeze it before any write.
4. BATCH-READ (P1): run ONE `workitem count` with `pql: title ~ "<parent-name-keyword>"` for duplicate-name screening (77 B, 891 ms — NEVER `workitem list` FULL for this), plus ONE `workitem list --pql 'stateGroup IN activeStates()'` (paginated, reused for the whole batch) to catch existing Subtasks under this Parent. Reuse both results for every group below — NEVER re-list per Subtask.
5. Create the Subtasks SEQUENTIALLY in the frozen order: ONE `workitem create` at a time, await its response, then the next — NEVER parallel/concurrent creates (Plane assigns human identifiers by creation time, so parallel creates scramble identifier order). If a create fails mid-batch, STOP; do not skip ahead. Each Subtask: `parent` = Parent UUID, `name` = `<verb> <object> (<FR-IDs>)`, `description_html` as ONE compact single-line string (no `\n`, no empty `<p>`/`<li>` per `../np-standards/references/rich-text-conventions.md`) with shape `<p><strong>Scope</strong></p><ul><li><p>...</p></li></ul><p><strong>Non-goals</strong></p><ul><li><p>...</p></li></ul><p><strong>Dependencies</strong></p><ul><li><p>...</p></li></ul>` naming blocking Subtask names. Treat the `create` response (full object incl. UUID) as read-back #1 — do NOT add a `retrieve`.
6. For each Subtask `workitem_comment create` `#INTENT` (subtask goal + explicit boundaries, compact shape per `../np-standards/references/intent-template.md`) + ONE `retrieve` read-back, then `workitem_comment create` `#SRS` (compact shape per `../np-standards/references/srs-template.md`) + ONE `retrieve` read-back (two writes + two read-backs per Subtask; read-back must show no empty `<p>` / text-less `<li>` nodes — else rewrite compact and re-verify; duplicate-marker rule applies: reuse the batch `comment list` partition from step 1, report and ask instead of creating a second).
7. Refuse artificial splitting: 1 Subtask per independently testable behavior; never split by file/layer alone; if PRD too vague to slice, stop and return the specific questions that block slicing.
8. Final verification: run ONE refresh `list` at the end WITHOUT the stateGroup filter (full scope — coverage must see Done Subtasks too), not per Subtask, to enumerate every Subtask identifier + every traceability link; assert each PRD FR is covered by ≥1 SRS or explicitly deferred with reason; assert identifier order matches creation order (Nth created Subtask carries the Nth identifier in the sequence — e.g. row 1 → smallest identifier, row 2 → next, ...); on mismatch report it as a defect with the expected vs actual mapping. Report coverage table in creation order. After success, update `.nalarplane/index/tasks.json` with the new Subtask entries, then write the run's ONE `#LOG` `perf` entry on the Parent via `np-log` (counters + within/over budget vs `np-standards` § Perf Budgets).

- One Subtask per requirement group with identifier, goal, and dependencies.
- `#INTENT` + `#SRS` comments per Subtask, each read-back verified.
- Coverage table: every PRD `FR-XXX` → covering Subtask(s) or deferred-with-reason.
- Every stop-and-ask point (missing/stale inputs in step 1, duplicates in step 6, vague-PRD refusal in step 7) MUST end with a 👉 CTA block per `np-standards` § Output CTA Convention (Kenapa/Apa/Bagaimana/Aksi).

## Rules

- SRS must be atomic, deterministic, testable, implementation-oriented.
- Creation order = identifier order: freeze PRD/stable-topological order before writing, then create Subtasks strictly one-by-one in that order — NEVER concurrent creates.
- `type_id`/`page`/`intake` writes forbidden; `Cycle`/`Module` assignment via `np-planning` (matrix-verified ops only).
- Rich-text HTML only, compact single-line (no `\n`, no empty `<p>`/`<li>`); marker format and verification policy owned by `np-standards`.
- On any MCP failure report `op + args + current state`; never treat `pending/` as stored.

## References

- `../np-standards/SKILL.md` — markers, rich-text, verification policy.
- `../np-plane-read/SKILL.md` — current-document reads and dependency inspection.
- `../np-plane-write/SKILL.md` — create + read-back mechanics.
- `../np-planning/SKILL.md` — ordering + Cycle/Module grouping.
