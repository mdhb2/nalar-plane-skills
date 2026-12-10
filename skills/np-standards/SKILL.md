---
name: np-standards
description: BASIC (Phase 2) owner of NPS shared rules — rich-text, document markers, status and verification policy. Referenced by other skills; do not duplicate its rules.
---

> BASIC — Phase 2 initial version. Covers only the rules needed for basic testing. Full templates land in Phase 5.

## Rules

### Rich-Text

- Plane Description and Comments MUST use HTML (`comment_html`, `description_html`).
- NEVER rely on raw Markdown for rendering in Plane.
- Verified round-trip: `<p>Probe <strong>rich-text</strong> write.</p>` saves and reads back exactly.

### Document Markers

- Five markers, stored as Plane Comments (not attachments): `#PRD`, `#SRS`, `#INTENT`, `#HANDOFF`, `#LOG`.
- Marker format: bold + underline — `<p><u><strong>#MARKER</strong></u> ...</p>`.
- Verified: `<p><u><strong>#LOG</strong></u> probe comment</p>` round-trips exactly.
- Before creating a marker comment, check whether one already exists (duplicate prevention).

### Status Policy (basic)

- Status follows the project's actual configuration — list states first, never assume fixed names.
- NEVER treat `In Progress` (or any status) as ownership or a lock. Plane is not a locking system.

### Verification Policy (basic)

- NEVER claim an operation succeeded before MCP confirms it.
- Every important write REQUIRES read-back verification (retrieve the item/comment after create/update).
- NEVER mark Done without evidence (implementation result + test result).

### Credential Policy

- No credentials of any kind in repo, examples, fixtures, or tests.
- Credentials only via MCP global config / environment.
- Request user approval for impactful or irreversible operations (delete, archive).

## References

- `../../docs/mcp-capability-matrix.md` — which MCP ops are verified on this runtime.
- `../../docs/skill-catalog.md` — full rule set planned for Phase 5.
