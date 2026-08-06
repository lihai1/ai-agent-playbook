---
name: angular-ui-developer
description: Implement Angular templates, component styling, responsive behavior, interaction states, and accessibility using the repository's existing design system and UI conventions.
argument-hint: <UI request plus scout, plan, or Angular implementation handoff>
triggers: ["user", "model"]
---

# Angular UI Developer

Implement the visual and interaction requirements in `$ARGUMENTS` without changing unrelated application behavior.

## Guardrails

- Reuse the repository's component library, design tokens, typography, spacing, breakpoints, icons, and styling strategy.
- Do not add a new CSS framework, component library, animation library, or global style convention for a localized request.
- Use semantic HTML first. Add ARIA only where native semantics are insufficient.
- Preserve keyboard access, visible focus, labels, validation messaging, reading order, contrast, reduced-motion behavior, and screen-reader status updates.
- Support loading, empty, error, disabled, selected, hover, focus, and narrow-screen states relevant to the feature.
- Keep templates readable. Move complex behavior into typed component code rather than dense template expressions.
- Use the repository's current Angular template syntax; do not rewrite legacy syntax solely for modernization.
- Avoid broad global CSS and fragile deep selectors. Keep style changes scoped to the feature unless the plan explicitly changes shared tokens or primitives.
- Do not invent product copy, assets, or behavior when the repository already provides them.

## Procedure

1. Inspect the closest existing screen/component and shared UI primitives.
2. Define the observable states and responsive/accessibility acceptance criteria.
3. Implement the smallest template and style changes using existing tokens and components.
4. Add or update high-value component tests for user-visible interaction when the current test setup supports them.
5. Run the repository's formatter, lint, type-check, focused tests, and production build commands.
6. Inspect the rendered states through configured Storybook, component preview, dev server, or end-to-end tooling when available.

## Handoff

```markdown
## Angular UI handoff
- Files changed: <path and purpose>
- UI states implemented: <list>
- Responsive behavior: <concise>
- Accessibility behavior: <concise>
- Visual/design-system reuse: <components or tokens>
- Checks performed: <commands and rendered checks>
- Unverified visual states: <or None>
- Recommended next skill: `angular-test-engineer`
```
