---
name: np-plane-read
description: Reads Plane data — projects, work items, Subtasks, comments with marker identification, Pages, Cycles, Modules — returning current documents. Triggers whenever a workflow needs current Plane data; reads only what is needed.
---

## Procedure

1. Resolve ids index-first: project UUID from `np-project-context` (fast path, zero MCP); work item via explicit identifier (`workitem retrieve_by_identifier`, e.g. `MDHB2-3`), UUID from context, or `.nalarplane/index/tasks.json` entry (identifier ↔ UUID) — no `retrieve` for id-only needs.
2. Read with the narrowest call that answers the question (run INDEPENDENT reads concurrently — measured 3.3× faster than serial: 1359 ms vs 4460 ms for 4 reads):
   - Project detail → `project retrieve` (slow path only: index miss/stale).
   - Duplicate/name check → `workitem count` with `pql: title ~ "<keyword>"` (77 B, 891 ms) — NEVER `workitem list` FULL (70 KB, 1958 ms) for existence checks.
   - Single work item → `workitem retrieve` (returns `description_html` among full fields). NEVER pass `fields` — it is broken on this runtime (returns all `null`, matrix § Forbidden).
   - Comments → ONE `workitem_comment list` (`per_page: 50`), partition ALL markers in memory (see step 4), then selective `retrieve` only for markers actually needed.
3. Subtasks: `workitem list` with `--pql 'stateGroup IN activeStates()'` (default — Todo + In Progress; drop/swap the pql ONLY on explicit user scope or when aggregating finished Subtasks, e.g. `np-slice` final coverage refresh stays full) + filter `parent` == Parent UUID client-side, paginate via `cursor` until exhausted. Rationale: PQL has NO `parent` field (matrix § Forbidden) — server-side subtask filtering is impossible; `stateGroup` filtering IS server-side (matrix § Probe 2026-12-11). Keep the single list and reuse it for every Subtask in the batch (see `np-slice` batch-read), never re-list per Subtask. Identifier absent from a scoped list (likely closed item) → ONE `retrieve_by_identifier`, never a widened re-list.
4. Current document: the newest comment carrying a marker (`#PRD`, `#SRS`, `#INTENT`, `#HANDOFF`, `#LOG` in bold + underline per `np-standards`) is the current document for that marker — partition ONE `comment list` result for all five markers at once, then selective `retrieve` per needed marker. NEVER one `comment list` per marker.
5. Cycles/Modules: resolve UUIDs from `.nalarplane/index/cycles.json` / `modules.json` first; `cycle list` / `module list` only on cache miss (both verified on the MDHB2 project: 2 cycles, 3 modules). States likewise: cache `state list` result per session, re-list only after HTTP 400 on `update`.
6. Pages: `page list` (+ `project_id`) / `retrieve` — verified working on this runtime. On read failure: report the failure and treat as empty; do not block the workflow.
7. Return only the data asked for. Do NOT fetch related items speculatively (token efficiency).

## Verified Behaviors (see mcp-capability-matrix.md)

- `project list` returns trimmed fields — use `retrieve` for full detail.
- `workitem retrieve` needs the UUID; resolve `PROJECT-N` identifiers via `retrieve_by_identifier`.
- `state list` with a project id gives the real workflow states — never assume fixed names.
- `workitem_type` is NOT available on this workspace's plan — never reference `type_id`.
- Page/Cycle/Module reads verified on this runtime (see matrix Tool Matrix).

- Rich-text comes back as HTML; report it as-is, do not convert to Markdown for Plane.
- Never assume a tool exists from API docs — this skill uses only matrix-verified ops.
- When the workflow cannot continue without the user (read failure blocking the task, ambiguous identity), end with a 👉 CTA block per `np-standards` § Output CTA Convention (Kenapa/Apa/Bagaimana/Aksi).
