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

1. Write: `comment create` `#LOG` per `../np-standards/references/log-template.md` (one entry per important event: decision, error, solution, verification-evidence) + read-back verification. Only then report success.
2. Read: `comment list` filtered by the `#LOG` marker for relevant entries; selective `retrieve` for the ones needed.
3. Append-only: corrections are new entries — never update or delete existing LOG entries.

## Output

- New `#LOG` entry location + read-back confirmation, or relevant LOG entries retrieved.

## Rules

- Important events only — never per-tool-call.
- Marker format and verification policy owned by `np-standards`.

## References

- `../np-standards/SKILL.md` (+ template `log-template.md`).
- `../np-plane-read/SKILL.md` — LOG reads.
- `../np-plane-write/SKILL.md` — LOG create + read-back.
- `../../docs/mcp-capability-matrix.md` — verified MCP ops.
