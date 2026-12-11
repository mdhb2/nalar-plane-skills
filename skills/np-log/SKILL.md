---
name: np-log
description: Records and reads decision/error/solution/verification LOG entries — relevant LOG reads included, never per-tool-call spam. Triggers on important decisions, errors, solutions, or verification results during execution.
---

## Trigger

- Important decision, error, solution, or verification result during execution.
- A workflow needs the relevant LOG history.

## Prerequisites

- Work item UUID/identifier resolved via `np-project-context`.

## Procedure

1. Write: `comment create` `#LOG` per `../np-standards/references/log-template.md` (one entry per important event: decision, error, solution, verification-evidence) + cheap read-back (ONE `retrieve`). Only then report success.
2. Mirror (Subtask work only): AFTER the Subtask `#LOG` read-back succeeds, write a link-only `#LOG` mirror on the Parent (`Kind: mirror`, Subtask identifier + Subtask comment id + kind/when — never body copy, shape: `log-template.md` § Mirror) + cheap read-back (ONE `retrieve`).
3. Perf entry (P2 — ONE per workflow run, written by the owning workflow `np-to-task`/`np-slice`/`np-execute`, not per event): `Kind: perf` with `mcp_calls`, `plane_io_ms`, `cache`, per-type reads/writes, `retries`, and within/over budget verdict per `np-standards` § Perf Budgets. Aggregated counts only — never per-call rows.
4. Read: reuse the caller's already-partitioned `comment list` (`#LOG` marker, mirrors included) where available; otherwise ONE `comment list` + selective `retrieve` for the entries needed.
5. Append-only: corrections are new entries — never update or delete existing LOG entries (perf and mirror entries included — a corrected run writes a new entry).
6. Done-summary (on Done-path close only): roll up the task's existing #LOG entries from the already-partitioned `comment list` (no fresh list) into ONE `Kind: done-summary` entry per `log-template.md` § Done-summary (how done + problem-to-solution rollup + evidence refs) + cheap read-back (ONE `retrieve`). Subtask done-summary gets a Parent link-only mirror like any Subtask #LOG.

## Output

- New `#LOG` entry location + cheap read-back confirmation, or relevant LOG entries retrieved.
- For `perf` entries: the aggregated counters + within/over budget verdict.
- When a user action is pending, end with a 👉 CTA block per `np-standards` § Output CTA Convention (Kenapa/Apa/Bagaimana/Aksi).

## Rules

- Important events only — never per-tool-call. Exception: ONE aggregated `perf` entry per workflow run (not spam — it is the run's instrument record).
- Marker format and verification policy owned by `np-standards`.

## References

- `../np-standards/SKILL.md` (+ template `log-template.md`).
- `../np-plane-read/SKILL.md` — LOG reads.
- `../np-plane-write/SKILL.md` — LOG create + read-back.
- `../../docs/mcp-capability-matrix.md` — verified MCP ops.
