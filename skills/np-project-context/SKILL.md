---
name: np-project-context
description: Identifies and validates the active project linking a local folder to Plane, including workspace match and task-from-conversation identification. Triggers when a workflow needs to know which project or task is active; asks instead of guessing.
---

## Procedure

1. Look for `.nalarplane/config.json` in the local project folder.
   - Missing → project is NOT initialized. Route to `np-init` (do not guess a project).
2. Read `projectId` and `workspace` from the config.
3. Validate via `project retrieve` with that id:
   - Success → compare retrieved project workspace against config `workspace`.
     - Match → project is active.
     - Mismatch → report expected vs actual, ask the user to re-run `np-init`. Do not proceed with the mismatched project.
   - Failure (not found / no access) → report the mismatch, ask the user to re-run `np-init`.
4. Task from conversation (only when the workflow needs a task):
   - Explicit identifier in context (e.g. `MDHB2-3` via `workitem retrieve_by_identifier`) or UUID already in context → resolve it and return the task.
   - Ambiguous or unnamed → `workitem list` for candidates, present them, and ask. NEVER pick a task by guessing.

## Config Format

```json
{
  "projectId": "<plane-project-uuid>",
  "workspace": "<workspace-slug>"
}
```

- No token, no credential of any kind in this file — ever.
- One folder links to exactly one Plane project.

## Rules (from np-standards)

- Shared marker, rich-text, status, and verification policies live in `np-standards`; this skill does not duplicate them.
- Ambiguous context → ask, never guess.
