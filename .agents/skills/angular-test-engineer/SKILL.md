---
name: angular-test-engineer
description: Validate Angular behavior and UI changes using the workspace's configured unit, component, router, HTTP, accessibility, and end-to-end test tooling.
argument-hint: <request, acceptance criteria, and Angular implementation/UI handoffs>
triggers: ["user", "model"]
---

# Angular Test Engineer

Test `$ARGUMENTS` against user-observable acceptance criteria.

## Guardrails

- Use the test runner and tooling already configured by the workspace: Vitest, Karma/Jasmine, Jest, Cypress, Playwright, Storybook, or project-specific alternatives.
- Do not migrate test runners or install new tools unless explicitly planned.
- Test public behavior and rendered DOM rather than private methods or implementation details.
- Use Angular testing utilities and existing helpers consistently, including `TestBed`, component fixtures, HTTP testing providers, router harnesses, and component harnesses when configured.
- Cover meaningful loading, success, empty, error, validation, navigation, permission, and interaction states affected by the change.
- Keep tests deterministic. Do not use arbitrary sleeps, real external services, broad snapshots, weakened assertions, or unjustified skips.
- Mock only system boundaries. Prefer realistic child components/services when isolation does not add value.

## Procedure

1. Read `package.json`, `angular.json`, test configs, CI workflows, and nearby specs to discover exact commands and conventions.
2. Run the narrowest affected unit or component tests first.
3. Add only missing high-value regression coverage.
4. Validate HTTP and router behavior with the project's Angular test utilities rather than real network/navigation dependencies.
5. Run broader frontend tests, lint/type checks, and a production build after focused tests pass.
6. Run configured end-to-end or accessibility checks when the acceptance criteria require browser-level evidence and the environment supports them.
7. Diagnose failures to root cause. Return implementation defects to `angular-developer` or presentation/accessibility defects to `angular-ui-developer`.

## Handoff

```markdown
## Angular test handoff
- Acceptance criteria checked: <criterion and result>
- Commands run: `<command>` — PASS | FAIL | BLOCKED
- Tests added/changed: <paths or None>
- Browser/accessibility checks: <results or BLOCKED reason>
- Failure diagnosis/fixes: <or None>
- Unverified items: <or None>
- Recommended next skill: `code-reviewer` when review is planned; otherwise `completion-verifier`
```
