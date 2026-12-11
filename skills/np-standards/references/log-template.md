# LOG Template (canonical)

Marker line:
<p><u><strong>#LOG</strong></u></p>

Entry kinds:
- decision
- error
- solution
- verification-evidence
- perf (P2 instrumentation — machine-written, compact; does NOT count as tool-call spam)

Canonical compact shape — ONE single line, no `\n` (see `rich-text-conventions.md`):
<p><u><strong>#LOG</strong></u></p><p><strong>Kind:</strong> decision | error | solution | verification-evidence</p><p><strong>When:</strong> YYYY-MM-DD</p><p><strong>What:</strong> ...</p><p><strong>Evidence:</strong></p><ul><li><p>...</p></li></ul><p><strong>Result:</strong> ...</p>
Rule: important-events-only, never per-tool-call. Exception: ONE `perf` entry per workflow run (aggregated counts, never per-call rows).

Perf entry compact shape (P2 — ONE entry per workflow run, appended to the run's HANDOFF-adjacent LOG):
<p><u><strong>#LOG</strong></u></p><p><strong>Kind:</strong> perf</p><p><strong>When:</strong> YYYY-MM-DDTHH:MM:SSZ</p><p><strong>What:</strong> workflow=<to-task|slice|execute-B|execute-A> task=&lt;IDENT&gt; mcp_calls=N plane_io_ms=T cache=<hit|miss|partial></p><p><strong>Evidence:</strong></p><ul><li><p>reads=R(w_list=W,w_get=G,c_list=C,c_get=G2) writes=W2(updates=U) retries=Rt</p></li></ul><p><strong>Result:</strong> <within|over> budget B (see np-standards § Perf Budgets)</p>

Mirror entry (link-only, written on the Parent — never body copy):
<p><u><strong>#LOG</strong></u></p><p><strong>Kind:</strong> mirror</p><p><strong>When:</strong> YYYY-MM-DD</p><p><strong>What:</strong> subtask=&lt;IDENT&gt; log=&lt;comment-id&gt; kind=&lt;original-kind&gt;</p><p><strong>Evidence:</strong></p><ul><li><p>see Subtask &lt;IDENT&gt; comment &lt;comment-id&gt;</p></li></ul><p><strong>Result:</strong> pointer only — body lives on the Subtask</p>
Rule: write the mirror AFTER the Subtask LOG read-back succeeds (comment id known); the mirror needs its own cheap read-back (ONE `retrieve`).

Done-summary entry (ONE per task, on Done-path close — user-confirmed or auto-done):
<p><u><strong>#LOG</strong></u></p><p><strong>Kind:</strong> done-summary</p><p><strong>When:</strong> YYYY-MM-DD</p><p><strong>What:</strong> done=user-confirmed|auto-done task=&lt;IDENT&gt;</p><p><strong>Summary:</strong></p><ul><li><p>problem X -&gt; solution Y</p></li></ul><p><strong>Evidence:</strong></p><ul><li><p>files: ...; tests: ...; AC: lolos per np-verify</p></li></ul><p><strong>Result:</strong> Done (or closest working state + reason)</p>
Rule: roll up the task's existing #LOG entries (decision/error/solution/verification-evidence) — one line per problem -&gt; solution, evidence refs only. Skip perf/mirror bodies. Subtask done-summary gets a Parent link-only mirror like any Subtask #LOG.
