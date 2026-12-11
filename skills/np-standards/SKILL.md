---
name: np-standards
description: Owner of NPS shared rules and canonical templates — rich-text, markers, INTENT/PRD/SRS/HANDOFF/LOG templates, status and verification policy. Referenced by other skills; do not duplicate its rules.
---

## Rich-Text

- Plane Description and Comments use HTML fields; never raw Markdown for Plane rendering. See `references/rich-text-conventions.md`.

## Document Markers


## Templates

- INTENT → `references/intent-template.md`.
- PRD → `references/prd-template.md` (14 canonical sections, use only relevant).
- SRS → `references/srs-template.md` (with traceability `PRD FR-XXX → this SRS`).
- HANDOFF → `references/handoff-template.md`; Parent aggregate → `references/parent-handoff-template.md`.
- LOG → `references/log-template.md` (important events only).
- Mirror: every Subtask `#LOG` gets a link-only `#LOG` mirror on the Parent (Subtask identifier + Subtask comment id + kind/when — never body copy); shape: `references/log-template.md` § Mirror.

## Status Policy

- Status follows the project's actual configuration — list states first, never assume fixed names.
- NEVER treat any status as ownership or a lock. Plane is not a locking system.
- Auto-`In Progress`: after implementation/coding work completes on a task, move it to `In Progress` automatically — no user confirmation needed (evidence = implementation result ref).
- Ask-before-`Done`: NEVER move to `Done` without explicit user confirmation for that task, EXCEPT on a prior explicit auto-`Done` instruction from the user for that task/run.
- Auto-`Done` still requires verification evidence (acceptance criteria met + green tests per Verification Policy). Without evidence refuse the auto-`Done`, stay at `In Progress`, and inform the user why + what evidence is missing.
- Done-LOG: every Done-path close writes ONE #LOG done-summary (how done + problem-to-solution rollup + evidence refs); shape: `references/log-template.md` § Done-summary.

## Default List Scope (P0 — activeStates default)

- Every `workitem list`/`count` defaults to `--pql 'stateGroup IN activeStates()'` (= Todo + In Progress via groups `unstarted`+`started`; mapping confirmed via `state list`, matrix § Probe 2026-12-11). Filter on GROUPS, never names — names vary per project.
- Full/unfiltered reads ONLY on: (a) explicit user scope ("semua", "done", "backlog", ...), (b) dup-checks (`np-to-task` — Done duplicates count), (c) coverage/HANDOFF aggregation over finished Subtasks (`np-slice` final refresh stays full).
- Cache-miss on a scoped index (identifier absent — likely closed item) → ONE `retrieve_by_identifier`, optionally merge into index. Never widen the batch list for one lookup.
- `tasks.json` envelope carries `scope` (the PQL used, or `full`); TTL/invalidation rules unchanged.
## Verification Policy

- NEVER claim an operation succeeded before MCP confirms it.
- Every important write REQUIRES read-back verification, CHEAP form: the `create`/`update` response (full object) counts as confirmation #1 + exactly ONE `retrieve`. NEVER `create → list → retrieve`.
- NEVER mark Done without evidence (implementation result + test result).

## Index Cache & TTL (P0/P1 performance)

- `.nalarplane/index/*.json` is the first source for UUIDs, identifiers, states, cycle/module ids. MCP `list` calls only on cache miss.
- `syncedAt` TTL: `tasks.json` 1 hour; `cycles/modules.json` 24 hours; state ids session-scoped (re-list only after HTTP 400 on `update`).
- Invalidation: every successful write updates (or invalidates) the affected index entry immediately; any HTTP 400/404 on a cached id forces ONE re-`list` + index refresh before reporting failure.
- Concurrent independent reads are REQUIRED where the procedure marks them (measured 3.3× faster than serial on this runtime).

## Perf Budgets (P2 instrumentation)

Budgets are MCP-call counts per workflow run (cache-hit path; retries excluded). Every run ends with exactly ONE `#LOG` `perf` entry (shape: `references/log-template.md`); exceeding budget (`Result: over`) is itself a finding to report, not a failure to hide.

| Workflow | Budget (calls) | Notes |
|---|---|---|
| `to-task` (1 Parent) | ≤ 6 | count + create + 2×(create+retrieve) + index update |
| `slice` (per Subtask, amortized) | ≤ 4 | create + INTENT + SRS + read-backs; batch `list`/`count` amortized |
| `execute` Mode B (1 Subtask) | ≤ 12 (≤ 16 on Done close) | batch-read 3–4 + In-Progress 2 + LOG + mirror 4 + HANDOFF 2 + status 2–3 (cached ids); Done close adds done-summary + mirror 4 |
| `execute` Mode A (N Subtasks) | ≤ 5 + 3×N (+4 per Done-closed Subtask) | 5 Parent-level + LOG-mini 2 + deferred HANDOFF/status amortized (no per-Subtask Parent mirror — aggregate HANDOFF carries the links); each Done close adds done-summary + mirror |

Counters to record in the `perf` entry: `mcp_calls`, `plane_io_ms` (sum of measured call durations), `cache` (hit/miss/partial), per-type reads/writes, `retries`. Never log per-call rows — one aggregated entry per run.

## Credential Policy

- No credential of any kind in repo, examples, fixtures, or tests.
- Access only via MCP global config / environment.
- Request user approval for impactful or irreversible operations (delete, archive).

## Output CTA Convention

- Every skill output that needs a user action MUST end with a CTA block: one `👉` line per pending action, naming Kenapa (why the user is needed), Apa (what is asked), Bagaimana (how — exact reply/command/click expected), and Aksi (what the user must do now). Aksi is always present; drop fields that are obvious.
- Canonical shape (one line per action): `👉 Kenapa: ... | Apa: ... | Bagaimana: ... | Aksi: ...`.
- No pending action → no CTA. NEVER decorate plain reports with `👉`.

## References

- `references/rich-text-conventions.md` — allowed tags, fields, mention syntax, round-trip rule.
- `references/intent-template.md`, `references/prd-template.md`, `references/srs-template.md`, `references/handoff-template.md`, `references/parent-handoff-template.md`, `references/log-template.md` — canonical templates.
- `../../docs/mcp-capability-matrix.md` — which MCP ops are verified on this runtime.
- `../../docs/skill-catalog.md` — skill contracts and test requirements.
