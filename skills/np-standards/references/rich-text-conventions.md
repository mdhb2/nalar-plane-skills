# Rich-Text Conventions (canonical)

Fields:
- `description_html` — work-item description.
- `comment_html` — work-item comment.

Allowed tags: `p`, `ul`, `li`, `strong`, `u`, `h1.editor-heading-block`.

Rules:
- Plane Description and Comments MUST use HTML fields above.
- NEVER rely on raw Markdown for rendering in Plane.
- Mention syntax: `@[<user uuid>]`.
- Round-trip rule: retrieve after every write; report success only when read-back matches what was sent.
