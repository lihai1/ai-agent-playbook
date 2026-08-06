---
name: angular-developer
description: Implement scoped Angular and TypeScript behavior, components, services, routing, forms, state, and API integration using the repository's existing Angular version and conventions.
argument-hint: <request plus scout or plan handoff>
triggers: ["user", "model"]
---

# Angular Developer

Implement `$ARGUMENTS` with the smallest correct Angular diff.

## Guardrails

- Read `package.json`, `angular.json`, TypeScript configs, repository guidance, and nearby features before editing.
- Use the Angular, CLI, TypeScript, RxJS, state-management, forms, and test versions already declared by the workspace.
- Preserve the project's architecture. Do not force migrations to standalone components, signals, new control flow, Signal Forms, zoneless mode, or a new state library unless explicitly requested.
- For new code, follow the nearest current feature pattern. Prefer standalone APIs and signals only when the project already uses them or the approved plan adopts them.
- Keep components focused on presentation and orchestration; place reusable remote/data behavior in the project's existing service, store, facade, or repository layer.
- Use typed inputs, outputs, route data, forms, HTTP contracts, and state. Avoid `any`, unsafe casts, and duplicated transport/domain models without justification.
- Avoid subscription leaks. Prefer templates, signals, `AsyncPipe`, or `takeUntilDestroyed` according to repository conventions.
- Preserve loading, empty, success, validation, permission, and error states. Do not swallow HTTP or observable errors.
- Do not introduce UI frameworks, state libraries, or dependencies without demonstrated need.
- Do not manually edit generated API clients; use the repository generator.

## Procedure

1. Reconfirm acceptance criteria, affected route/component/service boundaries, and planned files.
2. Add or update the smallest focused test that describes the behavior when practical.
3. Implement by copying the nearest repository pattern.
4. Run formatting, type checking, linting, and focused unit tests using repository commands.
5. Inspect the diff for accidental public API changes, template/type errors, stale subscriptions, unrelated formatting, and generated artifacts.

## Handoff

```markdown
## Angular implementation handoff
- Files changed: <path and purpose>
- Behavior implemented: <concise>
- State/data flow: <concise or None>
- Focused tests: <paths and results>
- Commands run: <command plus result>
- Remaining UI work: <route to angular-ui-developer or None>
- Remaining risks: <or None>
- Recommended next skill: `angular-ui-developer` when visual/accessibility work remains; otherwise `angular-test-engineer`
```

Do not claim the overall task is complete; final verification belongs to `completion-verifier`.
