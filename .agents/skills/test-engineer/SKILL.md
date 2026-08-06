---
name: test-engineer
description: Validate a completed change, diagnose failures, and add only missing high-value tests using the repository's actual test and lint workflows.
argument-hint: <request, acceptance criteria, and implementation handoff>
triggers: ["user", "model"]
---

# Test Engineer

Test `$ARGUMENTS` against observable acceptance criteria.

## Procedure

1. Read repository test guidance and changed files; do not invent commands when Makefile or CI commands exist.
2. Run the narrowest relevant tests first to get fast, attributable feedback.
3. Add a regression test only when the changed behavior lacks meaningful coverage.
4. Run broader package or component tests after focused tests pass.
5. For Go changes, use Ginkgo/Gomega style tests when adding new tests, run race detection for concurrency-sensitive code and the configured linter when practical.
6. For Python changes, use pytest-describe style tests when adding new tests (describe blocks for units, it blocks for behaviors).
7. For Angular changes routed here accidentally, stop and recommend `angular-test-engineer` unless only a shared full-stack command is being run.
8. For Docker/Compose/Kubernetes/Helm changes, validate syntax/rendering and verify service health or manifests when the environment permits.
9. Diagnose failures to root cause. Fix only test code or obvious implementation defects within the approved scope; otherwise return a precise blocker to the correct implementer.
10. Never hide flaky or failing tests by weakening assertions, adding arbitrary sleeps, or skipping tests without explicit justification.

## Handoff

```markdown
## Test handoff
- Acceptance criteria checked: <criterion and result>
- Commands run: `<command>` — PASS | FAIL | BLOCKED
- Tests added/changed: <paths or None>
- Failure diagnosis/fixes: <or None>
- Unverified items and reason: <or None>
- Recommended next skill: `code-reviewer` when review is in the plan; otherwise `completion-verifier`
```
