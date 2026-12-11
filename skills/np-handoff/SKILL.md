---
name: np-handoff
description: Manages HANDOFF resume state at session end or any resume point — reads, creates, and updates HANDOFF comments including Parent aggregates. Triggers at session end or any point where continuation state must be recorded.
---

## Trigger

- End of an execution session.
- Any resume point where continuation state must be recorded.

## Prerequisites

- Work item UUID/identifier resolved via `np-project-context`.
- Read `docs/mcp-capability-matrix.md`; use only verified MCP ops.

## Procedure

1. Read the current HANDOFF: reuse the caller's already-partitioned `comment list` (`#HANDOFF` marker) where available; otherwise ONE `comment list` for the newest `#HANDOFF` comment, then selective `retrieve`.
2. Create (`comment_html` per `../np-standards/references/handoff-template.md`) or update the existing HANDOFF (check the partitioned list first — update current instead of creating a second).
3. Read-back verification, CHEAP form: ONE `retrieve` on the created/updated comment. Only then report success.
4. Parent aggregate HANDOFF: roll up per-Subtask states per `../np-standards/references/parent-handoff-template.md` (evidence table + status summary + the run's `mcp_calls`/`plane_io_ms` perf line).

- Current `#HANDOFF` comment location + read-back confirmation (single Subtask) or per-Subtask evidence table + status summary (Parent).
- When the HANDOFF records open blockers or a resume decision the user must make, end with a 👉 CTA block per `np-standards` § Output CTA Convention (Kenapa/Apa/Bagaimana/Aksi).

## Rules

- HANDOFF is resume state, not activity LOG — never record per-tool-call history here.
- Never write without MCP confirm + read-back.
- Marker format and verification policy owned by `np-standards`.

## References

- `../np-standards/SKILL.md` (+ templates `handoff-template.md`, `parent-handoff-template.md`).
- `../np-plane-read/SKILL.md` — current HANDOFF reads.
- `../np-plane-write/SKILL.md` — create/update + read-back.
- `../../docs/mcp-capability-matrix.md` — verified MCP ops.
