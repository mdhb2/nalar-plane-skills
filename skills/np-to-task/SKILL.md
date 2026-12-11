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
2. Resolve + validate active project via `np-project-context` (index-first fast path — zero MCP on cache hit); on failure route to `np-init` and stop.
3. If user approval to create the task is not already in context, request explicit confirmation (name + project identifier) and stop until granted.
4. Duplicate prevention (P0 cheap form): `workitem count` with `pql: title ~ "<name-keyword>"` (77 B, 891 ms). Only if count > 0, follow with ONE `workitem list` to identify the candidate + its `comment list` for marker check. If duplicate found report identifier and ask, do not create. NEVER a blind `workitem list` FULL (70 KB) for this. Intentionally unfiltered — a Done item with the same name is still a duplicate.
5. `workitem create` with `project_id`, `name`, `description_html` containing exactly: ringkasan, tujuan, masalah, solusi tingkat-tinggi, roadmap singkat (HTML `<p>`/`<ul>`, no raw Markdown). The `create` response (full object incl. UUID) IS read-back #1 — do NOT add a `retrieve`.
6. `workitem_comment create` with `comment_html` = `<p><u><strong>#INTENT</strong></u> …tujuan + batas…</p>` + ONE `retrieve` (read-back #2); if an `#INTENT` comment already exists per step-4 check, report and ask instead of creating a second.
7. `workitem_comment create` with `comment_html` = `<p><u><strong>#PRD</strong></u> …only relevant PRD sections among the 14 canonical (Overview … References)…</p>` + ONE `retrieve` (read-back #3); same duplicate rule as #INTENT.
8. After success update `.nalarplane/index/tasks.json` with the new Parent entry, then write the run's ONE `#LOG` `perf` entry via `np-log` (counters + within/over budget vs `np-standards` § Perf Budgets). On any MCP failure report `op + args + current state` explicitly; never treat `pending/` as stored; never claim success before read-back.
- Parent identifier + UUID.
- Confirmation of read-back #1 (work item), #2 (`#INTENT`), #3 (`#PRD`).
- Duplicate or failure report when creation did not happen, with next action.
- Every confirmation gate in the Procedure (steps 3–4, duplicate-marker reports in steps 6–7) MUST be asked with a 👉 CTA block per `np-standards` § Output CTA Convention (Kenapa/Apa/Bagaimana/Aksi).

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
