---
name: np-master
description: Single entry point for NalarPlane Skills; detects NPS or Plane-related intent, checks project context, and routes to the right basic skill. Main workflow routing is a placeholder until Phase 4.
---

## Intent Detection

1. NPS-related or needs Plane access? → handle below. Otherwise → say so and do nothing.
2. User names a task explicitly (identifier like `MDHB2-3`, or a UUID in context)? → use it.
3. Task unclear or missing? → ask. NEVER guess a project or task.

## Project Check

1. `.nalarplane/config.json` missing → route to `np-init` (list projects, let the user choose).
2. Config present → validate the project via `np-project-context`.
3. Validation fails → report the mismatch, route back to `np-init`.

## Basic Routing

- Wants project info or data → `np-plane-read`.
- Wants to create/update a work item or comment → `np-plane-write` (requires user confirmation for new items; approval for deletes).
- Folder not linked yet → `np-init`.
- Needs shared rules (markers, rich-text, verification) → `np-standards` (referenced internally, not user-facing).

## Placeholders (Phase 4)

- Explore / clarify a need → `np-explore` (NOT YET IMPLEMENTED — say so, do not improvise the workflow).
- Turn an approved idea into a Parent Task + PRD → `np-to-task` (NOT YET IMPLEMENTED).
- Split a PRD into Subtasks + SRS → `np-slice` (NOT YET IMPLEMENTED).
- Implement a task → `np-execute` (NOT YET IMPLEMENTED).

For unimplemented targets: state plainly that the workflow is unavailable, record what the user wanted, and stop. Do not simulate the workflow.

## Rules (from np-standards)

- Keep routing minimal — call only the skill the request needs.
- Ambiguous task identity → ask for clarification, never assume.
