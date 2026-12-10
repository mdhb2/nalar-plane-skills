---
name: np-standards
description: Owner of NPS shared rules and canonical templates — rich-text, markers, INTENT/PRD/SRS/HANDOFF/LOG templates, status and verification policy. Referenced by other skills; do not duplicate its rules.
---

## Rich-Text

- Plane Description and Comments use HTML fields; never raw Markdown for Plane rendering. See `references/rich-text-conventions.md`.

## Document Markers

- Five markers stored as Plane Comments: `#PRD`, `#SRS`, `#INTENT`, `#HANDOFF`, `#LOG` (bold + underline). Check existence before creating. See marker lines in each template under `references/`.

## Templates

- INTENT → `references/intent-template.md`.
- PRD → `references/prd-template.md` (14 canonical sections, use only relevant).
- SRS → `references/srs-template.md` (with traceability `PRD FR-XXX → this SRS`).
- HANDOFF → `references/handoff-template.md`; Parent aggregate → `references/parent-handoff-template.md`.
- LOG → `references/log-template.md` (important events only).

## Status Policy

- Status follows the project's actual configuration — list states first, never assume fixed names.
- NEVER treat any status as ownership or a lock. Plane is not a locking system.

## Verification Policy

- NEVER claim an operation succeeded before MCP confirms it.
- Every important write REQUIRES read-back verification.
- NEVER mark Done without evidence (implementation result + test result).

## Credential Policy

- No credential of any kind in repo, examples, fixtures, or tests.
- Access only via MCP global config / environment.
- Request user approval for impactful or irreversible operations (delete, archive).

## References

- `references/rich-text-conventions.md` — allowed tags, fields, mention syntax, round-trip rule.
- `references/intent-template.md`, `references/prd-template.md`, `references/srs-template.md`, `references/handoff-template.md`, `references/parent-handoff-template.md`, `references/log-template.md` — canonical templates.
- `../../docs/mcp-capability-matrix.md` — which MCP ops are verified on this runtime.
- `../../docs/skill-catalog.md` — skill contracts and test requirements.
