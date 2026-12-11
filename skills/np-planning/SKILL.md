---
name: np-planning
description: Orders Subtasks by dependency and groups them by Cycle/Module — topological order plus verified assignment path. Triggers when slicing yields dependent Subtasks or grouping is needed.
---

## Trigger

- Slicing yields Subtasks with dependencies.
- Work items need Cycle/Module grouping.

## Prerequisites

- Subtask list with SRS dependency lines naming blocking Subtasks.
- Cycle/Module UUIDs resolved via `cycle list` / `module list` (match by name).

## Procedure

1. Build `blocks/blocked-by` pairs from SRS dependency lines; order topologically STABLY — groups with no dependency path between them keep their input (PRD appearance) order. Never reorder independent groups arbitrarily; output order is execution order.
2. Read cycles/modules from `.nalarplane/index/cycles.json` / `modules.json` first; call `cycle list` / `module list` only on cache miss, for grouping candidates.
3. Assign work items to Cycle/Module: `cycle manage_workitems --add-ids` / `module manage_workitems --add-ids`, then read back via `list_workitems`. If no verified write op applies (e.g. target cycle completed — rejected by Plane), record grouping by name in the output + HANDOFF with no assignment call.
4. Report order + grouping outcome.
- Execution order + dependency pairs + Cycle/Module assignment (or name-grouping when assignment is unavailable) with read-back confirmation.
- When assignment is unavailable or user input is needed, end with a 👉 CTA block per `np-standards` § Output CTA Convention (Kenapa/Apa/Bagaimana/Aksi).

## Rules

- Never require Epic/Milestone (unsupported on this workspace plan); `type_id` forbidden.
- Grouping policy owned by `np-standards`; assignment mechanics verified in the matrix.

## References

- `../np-standards/SKILL.md` — shared policies.
- `../np-plane-read/SKILL.md` — Subtask, Cycle, Module reads.
- `../np-plane-write/SKILL.md` — assignment + read-back.
- `../../docs/mcp-capability-matrix.md` — verified Cycle/Module ops.
