---
name: np-project-context
description: BASIC (Phase 2) identifies and validates the active project linking a local folder to Plane. Triggers when a workflow needs to know which project or task is active; asks instead of guessing.
---

> BASIC — Phase 2 initial version. Reads and validates `.nalarplane/config.json`; full task-from-conversation identification lands in Phase 5.

## Procedure

1. Look for `.nalarplane/config.json` in the local project folder.
   - Missing → project is NOT initialized. Route to `np-init` (do not guess a project).
2. Read `projectId` from the config.
3. Validate via `project retrieve` with that id:
   - Success → project is active.
   - Failure (not found / no access) → report the mismatch, ask the user to re-run `np-init`.
4. If the workflow also needs a task: use only a task the user named explicitly (identifier like `MDHB2-3` via `workitem retrieve_by_identifier`, or a UUID already in context).
   - Ambiguous or unnamed → ask the user. NEVER pick a project or task by guessing.

## Config Format (basic)

```json
{
  "projectId": "<plane-project-uuid>",
  "workspace": "<workspace-slug>"
}
```

- No token, no credential of any kind in this file — ever.
- One folder links to exactly one Plane project.

## Rules (from np-standards)

- Referenced rules live in `np-standards`; this skill does not duplicate them.
- Ambiguous context → ask, never guess (Test F).
