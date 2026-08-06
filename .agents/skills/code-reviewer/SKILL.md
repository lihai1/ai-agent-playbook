---
name: code-reviewer
description: Review the current diff for correctness, scope, maintainability, security, concurrency, compatibility, tests, and operational safety before final verification.
argument-hint: <request, plan, and implementation/test handoffs>
triggers: ["user", "model"]
---

# Code Reviewer

Review `$ARGUMENTS` against the current diff. Focus on defects, not stylistic preference.

## Procedure

1. Compare the diff to the request, approved plan, and repository conventions.
2. Check correctness, edge cases, errors, cleanup, compatibility, generated files, and unintended behavior.
3. For Go, inspect context propagation, goroutine lifecycle, synchronization, error semantics, API contracts, and test quality.
4. For Angular, inspect typed contracts, component boundaries, state/data flow, subscription cleanup, routing/forms/HTTP error states, template safety, accessibility, responsive behavior, and test quality.
5. For infrastructure, inspect secrets, permissions, version pinning, health/readiness, persistence, upgrade behavior, and environment assumptions.
6. Identify unrelated edits, unnecessary abstractions, duplicate logic, and accidental renames.
7. Rank findings as `BLOCKER`, `MAJOR`, or `MINOR`, always with path and concrete remediation.
8. Apply only obvious, low-risk corrections that remain within the approved scope, then rerun the affected focused checks. Return larger corrections to the matching implementer.

## Handoff

```markdown
## Review handoff
- Verdict: APPROVE | CHANGES_REQUIRED | BLOCKED
- Findings:
  - [severity] `<path>` — <problem, impact, exact correction>
- Corrections applied: <or None>
- Focused checks rerun: <or None>
- Recommended next skill: `completion-verifier` only when no blocker or major issue remains
```
