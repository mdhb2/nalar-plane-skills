---
name: np-master
description: Single entry point for NalarPlane Skills; detects intent, checks project context, and routes to the right basic or main-workflow skill.
---

## Intent Detection

1. NPS-related or needs Plane access? → handle below. Otherwise → say so and do nothing.
2. Classify BEFORE any project/task check and set `needs_project` / `needs_task`:
   - New idea / ambiguous need / asks to explore or clarify → `np-explore` path, `needs_project=false`, `needs_task=false`.
   - Approved exploration → create Parent Task + PRD → `np-to-task` path, `needs_project=true`, `needs_task=false` (task will be created, never asked).
   - Parent Task with current `#PRD` to split → `np-slice` path, `needs_project=true`, `needs_task=true`.
   - Subtask or Parent with SRS to implement → `np-execute` path, `needs_project=true`, `needs_task=true`.
   - Project info/data reads → `np-plane-read`, `needs_project=true`, `needs_task=false` unless a specific item is named.
   - Create/update work item or comment (outside `np-to-task`) → `np-plane-write`, `needs_project=true`.
   - Resume/HANDOFF/status/verify/planning/log → corresponding supporting skill, `needs_project=true`, `needs_task=true` (task required).
3. Task rule (only when `needs_task=true`): use explicit identifier (`MDHB2-3` or UUID in context) if present; if unclear or missing → ask, NEVER guess. When `needs_task=false` → do NOT ask for a task, proceed to routing.

## Project Check

1. If `needs_project=false` (the `np-explore` path) → SKIP this section entirely; go directly to `## Main Routing`. Do NOT require `.nalarplane/config.json`, do NOT route to `np-init`, do NOT validate.
2. Else (`needs_project=true`): (a) config missing → route to `np-init` (list projects, let the user choose); (b) config present → validate via `np-project-context`; (c) validation fails → report mismatch, route back to `np-init`.
3. `np-to-task` resolves the project AFTER exploration approval (its own step 2), so `unknown` at explore time is valid — record `project: unknown` per `np-explore` step 1 and continue.

## Basic Routing

- Wants project info or data → `np-plane-read`.
- Wants to create/update a work item or comment → `np-plane-write` (requires user confirmation for new items; approval for deletes).
- Folder not linked yet AND needs_project=true → `np-init`. (Never on the np-explore path.)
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

- MCP failure → report `op + args + current state`; never treat `pending/` as stored.
- Destructive ops (delete/archive) require user approval first.
- Every question or approval request to the user MUST end with a 👉 CTA block per `np-standards` § Output CTA Convention (Kenapa/Apa/Bagaimana/Aksi): ambiguous task identity, project choice, destructive-op approval.

## Rules (from np-standards)

- Keep routing minimal — call only the skill the request needs.
- Ambiguous task identity → ask for clarification, never assume.
