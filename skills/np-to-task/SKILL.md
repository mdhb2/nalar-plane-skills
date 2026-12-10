---
name: np-to-task
description: Turns approved exploration into a Plane Parent Task with Description plus #INTENT and #PRD comments and read-back verification; triggers after the user approves exploration and asks to create the task.
---

## Trigger

- User approved exploration output (9 headings from `np-explore`) and asks to create the task.
- User supplies an approved idea plus target project and asks for a Parent Task.
- Without approved exploration or explicit approval, do not create anything.

## Prerequisites

- Approved exploration output with the 9 `np-explore` headings; gaps must be asked for, never invented.
- Active project resolved via `np-project-context` and validated with `project retrieve`.
- Read `docs/mcp-capability-matrix.md` before any MCP call; use only verified ops.

## Procedure

1. Require approved exploration output (9 headings); if missing/incomplete, ask for the gaps and stop — do not invent requirements.
2. Resolve + validate active project via `np-project-context` (`project retrieve` must succeed); on failure route to `np-init` and stop.
3. If user approval to create the task is not already in context, request explicit confirmation (name + project identifier) and stop until granted.
4. Duplicate prevention: `workitem list` (project_id) to check for same-name Parent Task + `workitem_comment list` on candidates; if duplicate found report identifier and ask, do not create.
5. `workitem create` with `project_id`, `name`, `description_html` containing exactly: ringkasan, tujuan, masalah, solusi tingkat-tinggi, roadmap singkat (HTML `<p>`/`<ul>`, no raw Markdown).
6. Immediately `workitem retrieve` the new UUID (read-back #1); abort reporting args + state on mismatch.
7. `workitem_comment create` with `comment_html` = `<p><u><strong>#INTENT</strong></u> …tujuan + batas…</p>`; then `workitem_comment list` + `retrieve` to verify (read-back #2); if an `#INTENT` comment already exists, report and ask instead of creating a second.
8. `workitem_comment create` with `comment_html` = `<p><u><strong>#PRD</strong></u> …only relevant PRD sections among the 14 canonical (Overview … References)…</p>`; read-back via `retrieve` (read-back #3); same duplicate rule as #INTENT.
9. On any MCP failure report `op + args + current state` explicitly; never treat `pending/` as stored; never claim success before read-back.
10. Report Parent identifier (`<IDENT>-<seq>`), UUID, and the three read-back confirmations.

## Output

- Parent identifier + UUID.
- Confirmation of read-back #1 (work item), #2 (`#INTENT`), #3 (`#PRD`).
- Duplicate or failure report when creation did not happen, with next action.

## Rules

- Confirmation gate mandatory: no `workitem create` without explicit user approval.
- `type_id` forbidden (matrix: `workitem_type` unsupported on this workspace plan).
- `page` writes forbidden for this skill (Parent/PRD live as work item + comments); `page` reads via `np-plane-read`. `intake` ops unused — Matrix `Belum diuji`.
- Rich-text HTML only (`description_html`, `comment_html`); never raw Markdown for Plane rendering.
- Marker format, duplicate prevention, credential handling, and verification policy owned by `np-standards` — follow, do not copy.

## References

- `../np-standards/SKILL.md` — markers, rich-text, verification policy.
- `../np-project-context/SKILL.md` — project resolution and validation.
- `../np-plane-read/SKILL.md` — duplicate checks and current-document reads.
- `../np-plane-write/SKILL.md` — create + read-back mechanics.
- `../../docs/mcp-capability-matrix.md` — verified MCP ops on this runtime.
