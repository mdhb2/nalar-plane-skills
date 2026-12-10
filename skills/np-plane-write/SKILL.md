---
name: np-plane-write
description: BASIC (Phase 2) creates and updates Plane work items and comments with read-back verification. Triggers when a workflow must persist data to Plane; always reads before writing and verifies after.
---

> BASIC — Phase 2 initial version. Work item + comment create/update only. Page, Cycle, Module writes land in Phase 5.

## Procedure

1. Read before write: retrieve the current item (`workitem retrieve`) or list existing comments (`workitem_comment list`) first.
2. Duplicate prevention: if a comment with the same marker (`#PRD`, `#SRS`, `#INTENT`, `#HANDOFF`, `#LOG` in bold + underline) already exists and the intent is to create, do NOT create a second one — report it and ask.
3. Write with HTML:
   - Work item → `workitem create` / `workitem update` with `description_html`.
   - Comment → `workitem_comment create` / `workitem_comment update` with `comment_html`, e.g. `<p><u><strong>#LOG</strong></u> text</p>`.
4. Read-back verification (REQUIRED): retrieve the created/updated item or comment and confirm the content matches what was sent. Only then report success.
5. Handle failure explicitly: report which op failed, with what args, and what the current state is. `pending/` is never treated as stored.

## Verified Behaviors (see mcp-capability-matrix.md)

- `description_html` wins over `description_stripped` when both are given.
- Comment create AND update are supported (update verified: `v1` → `v2 updated`).
- Delete works but is irreversible — request user approval first.

## Rules (from np-standards)

- Marker format, credential policy, and verification policy are owned by `np-standards`.
- Follow Plane permissions; never invent an access path outside MCP.
