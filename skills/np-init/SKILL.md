---
name: np-init
description: Initializes a local folder by linking it to one user-chosen Plane project, then builds local task index. Triggers when a folder has no .nalarplane/ config or index is missing/stale; never picks a project by guessing.
---

## Procedure

1. Check for an existing `.nalarplane/config.json`.
   - Present → read it, validate the project via `project retrieve`, then refresh the index (step 6). Do NOT overwrite without user approval.
2. List available projects via `project list` and show the user names + identifiers.
3. Ask the user to CHOOSE one project. NEVER pick automatically, even if there is only one candidate.
4. Write `.nalarplane/config.json`:

```json
{
  "projectId": "<chosen-plane-project-uuid>",
  "workspace": "<workspace-slug>"
}
```

5. Validate the link: `project retrieve` with the chosen id must succeed. Stop on failure — do not build an index for an unvalidated project.
6. Build the index (REQUIRED — FR-006 §5.5, not optional):
   - Create dirs: `.nalarplane/index/` and `.nalarplane/pending/` (keep a `.gitkeep` in `pending/` so empty dir survives VCS).
   - Get the project `identifier` (e.g. `MDHB2`) from the step-5 `project retrieve` — needed to build task identifiers below.
    - tasks → `workitem list --project-id <id> --pql 'stateGroup IN activeStates()'` (paginate: follow `cursor` until exhausted; empty result is valid, not an error). Default scope = active work only (Todo + In Progress); full scope ONLY on explicit user request — then envelope `scope` = `full`.
     - cycles → `cycle list --project-id <id>`.
     - modules → `module list --project-id <id>`.
     - pages → `page list --project-id <id>` (on failure write empty list and report it — page reads fall back to empty, never block).
   - Write four files (metadata + IDs only, never bodies):
     - `.nalarplane/index/tasks.json`
     - `.nalarplane/index/cycles.json`
     - `.nalarplane/index/modules.json`
     - `.nalarplane/index/pages.json`
   - File shape (same envelope for all four; keys differ per type):
     - `tasks.json`: `items[].{identifier, id, sequence_id, name, state, state_group, priority, parent, cycle_id}`.
       `identifier` is CONSTRUCTED as `<projectIdentifier>-<sequence_id>` (e.g. `MDHB2-7`) — `workitem list` returns `sequence_id` but no `identifier` field; resolve a single item via `retrieve_by_identifier` when the UUID is needed.
     - `cycles.json`: `items[].{id, name, start_date, end_date}` (`cycle list` returns no `status` field — derive current/upcoming/completed from dates only if needed).
     - `modules.json`: `items[].{id, name, status}`.
     - `pages.json`: `items[].{id, name}`.
    - Envelope: `{"projectId": "<uuid>", "syncedAt": "<ISO-8601 UTC>", "scope": "<pql-or-full>", "count": N, "items": [...]}` (`scope` records which PQL built this index, e.g. `stateGroup IN activeStates()` or `full`).
    - Empty source → `{"projectId": "...", "syncedAt": "...", "scope": "<pql-or-full>", "count": 0, "items": []}`.
8. On any fetch/write failure: report which call failed with what args and what the current state is. Stage nothing as success — `pending/` holds only operations not yet confirmed by MCP, never treated as stored.

- Config holds ids only — no token, no credential of any kind, ever.
- Index holds metadata + IDs only — never description/comment bodies; Plane stays Source of Truth.
- One folder links to exactly one Plane project.
- Destructive overwrite requires user approval.
- The project-choice question (step 3) and every approval request MUST use a 👉 CTA block per `np-standards` § Output CTA Convention (Kenapa/Apa/Bagaimana/Aksi).
- Never assume a tool exists from API docs — index uses only matrix-verified ops (`docs/mcp-capability-matrix.md`).
- Shared marker, rich-text, status, and verification policies are owned by `np-standards`; this skill references them, never copies them.
