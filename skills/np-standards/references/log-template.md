# LOG Template (canonical)

Marker line:
<p><u><strong>#LOG</strong></u></p>

Entry kinds:
- decision
- error
- solution

Canonical compact shape — ONE single line, no `\n` (see `rich-text-conventions.md`):
<p><u><strong>#LOG</strong></u></p><p><strong>Kind:</strong> decision | error | solution | verification-evidence</p><p><strong>When:</strong> YYYY-MM-DD</p><p><strong>What:</strong> ...</p><p><strong>Evidence:</strong></p><ul><li><p>...</p></li></ul><p><strong>Result:</strong> ...</p>
Rule: important-events-only, never per-tool-call.
