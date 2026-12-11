---
name: np-plane-write
description: Creates and updates Plane work items, comments, Pages, and Cycle/Module assignments with read-back verification. Triggers when a workflow must persist data to Plane; always reads before writing and verifies after.
---

## Procedure

1. Read before write — cheapest sufficient check: for comment-marker duplicate prevention reuse the caller's already-partitioned `comment list` (see `np-plane-read` step 4); only `retrieve` the item when the workflow will overwrite its body. NEVER a fresh `list` + `list` + `retrieve` chain per write.
2. Duplicate prevention: if a comment with the same marker (`#PRD`, `#SRS`, `#INTENT`, `#HANDOFF`, `#LOG` in bold + underline) already exists and the intent is to create, do NOT create a second one — report it and ask.
3. Write with HTML (ONE compact single-line string, no `\n`, no empty `<p>` / text-less `<li>` — see `../np-standards/references/rich-text-conventions.md`):
   - Work item → `workitem create` / `workitem update` with `description_html`. Cycle/Module assignment is NOT a work-item field — assign after the item exists (step 4).
   - Comment → `workitem_comment create` / `workitem_comment update` with `comment_html`, e.g. `<p><u><strong>#LOG</strong></u> text</p>`.
   - Page → `page create` with `name` + `description_html` (+ `project_id` for project pages). Deleting a page requires archiving first (`page archive`, then `page delete`).
4. Cycle/Module assignment: resolve the cycle/module UUID from `.nalarplane/index/cycles.json` / `modules.json` first (`cycle list` / `module list` only on cache miss, match by name), then `cycle manage_workitems --add-ids <item>` / `module manage_workitems --add-ids <item>`, then read back via `list_workitems`. Notes: `cycle create` requires `owned_by` (a member id); adding items to a completed cycle is rejected — report it and group by name instead.
5. Read-back verification, CHEAP form (REQUIRED): `create`/`update` already returns the full object — treat that response as confirmation #1 and follow with exactly ONE `retrieve` (comment ~1015 ms, item ~1591 ms). NEVER `create → list → retrieve` (saves ~1 call / ~1–2 s per write). For assignments read back via `list_workitems`. Only then report success. After every successful write, update the matching `.nalarplane/index/*.json` entry (or invalidate it) so later reads stay index-first.
6. Handle failure explicitly: report which op failed, with what args, and what the current state is. `pending/` is never treated as stored.

## Verified Behaviors (see mcp-capability-matrix.md)

- `description_html` wins over `description_stripped` when both are given.
- Comment create AND update are supported (update verified: `v1` → `v2 updated`).
- Page create/retrieve/archive/delete verified on this runtime (probe page created, read back, archived, deleted).
- Cycle `manage_workitems` add + `list_workitems` read-back verified on an active cycle; `create` needs `owned_by`.
- Module `manage_workitems` add/remove + `list_workitems` read-back verified.
- Delete works but is irreversible — request user approval first.

- Marker format, credential policy, and verification policy are owned by `np-standards`.
- Follow Plane permissions; never invent an access path outside MCP.
- Every duplicate-marker report (step 2), failure report (step 6), and approval request MUST end with a 👉 CTA block per `np-standards` § Output CTA Convention (Kenapa/Apa/Bagaimana/Aksi).
