---
name: np-plane-read
description: BASIC (Phase 2) reads Plane data — projects, work items, comments — and identifies document markers. Triggers whenever a workflow needs current Plane data; reads only what is needed.
---

> BASIC — Phase 2 initial version. Project / work item / comment reads only. Page, Cycle, Module reads land in Phase 5.

## Procedure

1. Resolve ids first: project UUID from `np-project-context`; work item via explicit identifier (`workitem retrieve_by_identifier`, e.g. `MDHB2-3`) or UUID from context.
2. Read with the narrowest call that answers the question:
   - Project detail → `project retrieve`.
   - Work item list → `workitem list` (with `project_id`; omit it only to search the whole workspace).
   - Single work item → `workitem retrieve` (returns `description_html` among full fields).
   - Comments → `workitem_comment list`, then `retrieve` for the one needed.
3. When reading comments, identify document markers: `<u><strong>#PRD</strong></u>`, `#SRS`, `#INTENT`, `#HANDOFF`, `#LOG` (bold + underline per `np-standards`). The newest comment carrying a marker is the current document for that marker.
4. Return only the data asked for. Do NOT fetch related items speculatively (token efficiency).

## Verified Behaviors (see mcp-capability-matrix.md)

- `project list` returns trimmed fields — use `retrieve` for full detail.
- `workitem retrieve` needs the UUID; resolve `PROJECT-N` identifiers via `retrieve_by_identifier`.
- `state list` with a project id gives the real workflow states — never assume fixed names.
- `workitem_type` is NOT available on this workspace's plan — never reference `type_id`.

## Rules (from np-standards)

- Rich-text comes back as HTML; report it as-is, do not convert to Markdown for Plane.
- Never assume a tool exists from API docs — this skill uses only matrix-verified ops.
