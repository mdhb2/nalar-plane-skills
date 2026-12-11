---
name: np-explore
description: Clarifies ambiguous user needs into exploration output ready for PRD; triggers on new-feature or unclear requests, refuses Plane writes and coding.
---

## Trigger

- New feature, vague idea, or unclear request that is not yet actionable.
- User asks to explore or clarify before creating a Plane task.
- This skill NEVER triggers Plane writes or code changes.

## Prerequisites

- No Plane access required to start.
- Project context is best-effort: try `np-project-context`, continue locally if unavailable.
- Read `docs/mcp-capability-matrix.md` before any Plane read so only verified ops are used.

1. Attempt project context via `np-project-context` (read `.nalarplane/config.json`, validate with `project retrieve`); if uninitialized or validation fails, CONTINUE exploration locally without forcing `np-init` and record `project: unknown`.
2. Only call `np-plane-read` if project validated AND user references existing work (identifier like `MDHB2-N` or UUID in context); otherwise do zero Plane calls.
3. Ask stepwise in small batches (max 3 questions per turn): problem → current situation → goals → requirements → business rules → constraints → edge cases; after each answer update working draft and separate `Facts` vs `Assumptions`.
4. Stop when the 9 output headings can be filled or only explicit `Open Questions` remain; do not over-question.
5. Emit `## Output` with exactly these 9 headings: Problem Statement, Goals, Current Situation, Requirements, Business Rules, Constraints, Non-goals, Open Questions, Decisions.
6. End by asking user approval to proceed to `np-to-task` with a 👉 CTA block per `np-standards` § Output CTA Convention (Kenapa/Apa/Bagaimana/Aksi); on approval state the handoff, do not create anything.
## Output

- Problem Statement: one paragraph stating the problem in user terms.
- Goals: numbered list of desired outcomes.
- Current Situation: what exists today and what hurts.
- Requirements: numbered functional needs (candidate `FR-NNN`).
- Business Rules: numbered domain rules (candidate `BR-NNN`).
- Constraints: technical, time, or scope limits.
- Non-goals: explicitly out of scope.
- Open Questions: anything still unknown, each with owner.
- Decisions: Facts vs Assumptions table; every assumption labeled as such.

## Rules

- NEVER create/update any Plane work item or comment from this skill.
- NEVER write code.
- NEVER promote an assumption to fact.
- On request that is already clear and actionable, say exploration is unnecessary and route back to `np-master` (negative case).
- Max 3 questions per turn; stop when output headings are fillable.
- Approval to proceed to `np-to-task` must be explicit; do not auto-advance.

## References

- `../np-project-context/SKILL.md` — project resolution and validation.
- `../np-plane-read/SKILL.md` — narrow reads when existing work is referenced.
- `../../docs/mcp-capability-matrix.md` — which MCP ops are verified on this runtime.
