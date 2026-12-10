---
name: np-verify
description: Delivers the pre-Done verdict from acceptance criteria plus implementation and test results — lolos/gagal with evidence, writes nothing. Triggers before any task moves to Done.
---

## Trigger

- Before a task status moves to Done.

## Prerequisites

- Acceptance criteria list (PRD/SRS) + implementation diff/test output supplied as input.

## Procedure

1. Check each acceptance criterion against the implementation result and test output: observable, testable, met or unmet.
2. Output the verdict: lolos (all AC met + evidence bundle) or gagal (naming unmet requirements + evidence).
3. This skill makes no Plane calls — the caller (`np-execute`) handles LOG/HANDOFF/status from the verdict.

## Output

- Verdict lolos/gagal + unmet requirements + evidence bundle.

## Rules

- Without evidence no pass — never verdict lolos on missing test output.
- No Plane calls from this skill.
- Verification policy owned by `np-standards`.

## References

- `../np-standards/SKILL.md` — verification policy.
- `../../docs/skill-catalog.md` — test requirements.
