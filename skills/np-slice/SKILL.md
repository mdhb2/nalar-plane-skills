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

1. Inputs required: Parent UUID/identifier + current `#INTENT` + current `#PRD` (newest comment per marker via `workitem_comment list`); if any missing/stale, stop and say what is missing.
2. `workitem retrieve` Parent + read technical context (source files only as needed for sizing; no code changes).
3. Group PRD functional requirements into requirement groups; list dependencies between groups as `blocks/blocked-by` pairs; order groups topologically via `np-planning`.
4. For each group `workitem create` one Subtask with `parent` = Parent UUID, `name` = `<verb> <object> (<FR-IDs>)`, `description_html` as ONE compact single-line string (no `\n`, no empty `<p>`/`<li>` per `../np-standards/references/rich-text-conventions.md`) with shape `<p><strong>Scope</strong></p><ul><li><p>...</p></li></ul><p><strong>Non-goals</strong></p><ul><li><p>...</p></li></ul><p><strong>Dependencies</strong></p><ul><li><p>...</p></li></ul>` naming blocking Subtask names.
5. For each Subtask `workitem retrieve` read-back, then `workitem_comment create` `#INTENT` (subtask goal + explicit boundaries, compact shape per `../np-standards/references/intent-template.md`) + read-back, then `workitem_comment create` `#SRS` (compact shape per `../np-standards/references/srs-template.md`) + read-back (three read-backs per Subtask; read-back must show no empty `<p>` / text-less `<li>` nodes — else rewrite compact and re-verify; duplicate-marker rule applies: check `comment list` first, report and ask instead of creating a second).
6. Refuse artificial splitting: 1 Subtask per independently testable behavior; never split by file/layer alone; if PRD too vague to slice, stop and return the specific questions that block slicing.
7. Final verification: list every Subtask identifier + every traceability link; assert each PRD FR is covered by ≥1 SRS or explicitly deferred with reason; report coverage table.

## Output

- One Subtask per requirement group with identifier, goal, and dependencies.
- `#INTENT` + `#SRS` comments per Subtask, each read-back verified.
- Coverage table: every PRD `FR-XXX` → covering Subtask(s) or deferred-with-reason.

## Rules

- SRS must be atomic, deterministic, testable, implementation-oriented.
- `type_id`/`page`/`intake` writes forbidden; `Cycle`/`Module` assignment via `np-planning` (matrix-verified ops only).
- Rich-text HTML only, compact single-line (no `\n`, no empty `<p>`/`<li>`); marker format and verification policy owned by `np-standards`.
- On any MCP failure report `op + args + current state`; never treat `pending/` as stored.

## References

- `../np-standards/SKILL.md` — markers, rich-text, verification policy.
- `../np-plane-read/SKILL.md` — current-document reads and dependency inspection.
- `../np-plane-write/SKILL.md` — create + read-back mechanics.
- `../np-planning/SKILL.md` — ordering + Cycle/Module grouping.
