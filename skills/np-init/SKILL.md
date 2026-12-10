---
name: np-init
description: BASIC (Phase 2) initializes a local project folder by linking it to one user-chosen Plane project. Triggers when a folder has no .nalarplane/ config; never picks a project by guessing.
---

> BASIC — Phase 2 initial version. Creates `.nalarplane/config.json` only; index metadata files land in Phase 5.

## Procedure

1. Check for an existing `.nalarplane/config.json`.
   - Present → read it, validate the project via `project retrieve`, report the link. Do NOT overwrite without user approval.
2. List available projects via `project list` and show the user names + identifiers.
3. Ask the user to CHOOSE one project. NEVER pick automatically, even if there is only one candidate.
4. Write `.nalarplane/config.json`:

```json
{
  "projectId": "<chosen-plane-project-uuid>",
  "workspace": "<workspace-slug>"
}
```

5. Validate the link: `project retrieve` with the chosen id must succeed.
6. Report the linked project name and identifier back to the user.

## Rules (from np-standards)

- Config holds ids only — no token, no credential of any kind, ever.
- One folder links to exactly one Plane project.
- Destructive overwrite requires user approval.
