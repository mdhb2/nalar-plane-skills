# Rich-Text Conventions (canonical)

Fields:
- `description_html` — work-item description.
- `comment_html` — work-item comment.

Allowed tags: `p`, `ul`, `li`, `strong`, `u`, `code`, `h1.editor-heading-block`.

Compact rule (REQUIRED — this is what keeps Plane rendering clean):
- Send `description_html` / `comment_html` as ONE single line: no `\n`, no line breaks between tags.
- Canonical list item shape: `<li><p>text</p></li>`.
- FORBIDDEN: whitespace-only text nodes between block tags (`<ul>\n<li>`, `<li>\n<p>`, `</p>\n</li>`), empty paragraphs (`<p></p>`, `<p>\n</p>`), empty items (`<li>` with no text). Plane renders each of these as a blank bullet/paragraph — the "berantakan" bug seen on Subtask writes (Parent writes stayed clean because they were compact).
- Canonical comment shape: `<p><u><strong>#MARKER</strong></u></p><p><strong>Heading</strong></p><ul><li><p>text</p></li></ul>...` — see per-marker templates for exact field order.

Rules:
- Plane Description and Comments MUST use HTML fields above.
- NEVER rely on raw Markdown for rendering in Plane.
- Mention syntax: `@[<user uuid>]`.
- Round-trip rule: retrieve after every write; report success only when read-back matches what was sent AND contains no empty `<p>` / text-less `<li>` nodes — else rewrite compact and re-verify.
