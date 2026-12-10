---
name: np-master
description: Single entry point for NalarPlane Skills; detects intent, checks project context, and routes to the right basic or main-workflow skill.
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

## Main Routing

- Ambiguous need or new idea to clarify → `np-explore`.
- Approved exploration to turn into a Parent Task + PRD → `np-to-task`.
- Parent Task with current #PRD ready to split into Subtasks + SRS → `np-slice`.
- Subtask or Parent with SRS ready to implement → `np-execute`.

## Supporting Routing

- Resume point or HANDOFF needed → `np-handoff`.
- Record/fetch decision/error/solution/verification → `np-log`.
- Status must reflect real condition → `np-status`.
- Pre-Done verdict needed → `np-verify`.
- Order/group Subtasks, Cycle/Module grouping → `np-planning`.

## Context Awareness

- Prefer the current conversation's project/task identifiers over re-asking.
- Carry forward known evidence (test output refs, verification verdicts) when routing to `np-status`/`np-verify`.

## Error Handling

- MCP failure → report `op + args + current state`; never treat `pending/` as stored.
- Destructive ops (delete/archive) require user approval first.

## Rules (from np-standards)

- Keep routing minimal — call only the skill the request needs.
- Ambiguous task identity → ask for clarification, never assume.
