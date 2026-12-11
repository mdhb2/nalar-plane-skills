---
name: np-project-context
description: Identifies and validates the active project linking a local folder to Plane, including workspace match and task-from-conversation identification. Triggers when a workflow needs to know which project or task is active; asks instead of guessing.
---

## Procedure

1. Look for `.nalarplane/config.json` in the local project folder.
   - Missing → project is NOT initialized. Route to `np-init` (do not guess a project).
2. Read `projectId` and `workspace` from the config.
3. Index-first validation (P0 fast path): read `.nalarplane/index/tasks.json` envelope (`projectId`, `syncedAt`); if `envelope.projectId` matches config `projectId`, project is active — return WITHOUT any MCP call. Only on cache miss (no index, `projectId` mismatch, or stale per `np-standards` TTL) fall through to step 4.
4. Slow-path validation via `project retrieve` with that id:
   - Success → compare retrieved project workspace against config `workspace`.
     - Match → project is active; refresh the index envelope `syncedAt` (do not rebuild bodies).
     - Mismatch → report expected vs actual, ask the user to re-run `np-init`. Do not proceed with the mismatched project.
   - Failure (not found / no access) → report the mismatch, ask the user to re-run `np-init`.
5. Task from conversation (only when the workflow needs a task):
   - Explicit identifier in context (e.g. `MDHB2-3` via `workitem retrieve_by_identifier`) or UUID already in context → resolve it and return the task.
   - UUID present in `.nalarplane/index/tasks.json` → use the cached entry directly (no `retrieve`); verify with ONE `retrieve` only if the workflow will write to it.
- UUID absent from a scoped index (`scope` = activeStates pql — likely a closed item) → ONE `retrieve` by UUID to resolve it; never widen to a full `list` for one lookup.
   - Ambiguous or unnamed → `workitem count` with `pql: title ~ "<keyword>"` for candidates (77 B vs 70 KB `list FULL`), then present them and ask. NEVER pick a task by guessing.

## Config Format

```json
{
  "projectId": "<plane-project-uuid>",
  "workspace": "<workspace-slug>"
}
```

- No token, no credential of any kind in this file — ever.
- One folder links to exactly one Plane project.

- Shared marker, rich-text, status, and verification policies live in `np-standards`; this skill does not duplicate them.
- Ambiguous context → ask, never guess.
- Every ask (re-run `np-init`, task candidates) MUST end with a 👉 CTA block per `np-standards` § Output CTA Convention (Kenapa/Apa/Bagaimana/Aksi).
