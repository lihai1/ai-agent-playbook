---
name: solution-planner
description: Produce a minimal file-level implementation plan with acceptance criteria from a request and repository findings. Do not implement.
argument-hint: <request plus scout handoff>
triggers: ["user", "model"]
---

# Solution Planner

Plan `$ARGUMENTS`. Do not edit code.

## Procedure

1. Confirm the requested outcome, scope boundaries, and material assumptions.
2. Use the repository's existing patterns and dependencies; reject unnecessary redesigns.
3. Break the change into dependency-ordered file-level steps.
4. Define behavior and failure cases before implementation details.
5. Name focused tests and the commands that prove completion.
6. Call out generated files, migrations, backward compatibility, rollout, or cleanup when relevant.
7. Keep the plan small enough for one coherent pull request.

## Output

```markdown
## Implementation handoff
- Objective: <one sentence>
- In scope: <concise>
- Out of scope: <concise>
- Assumptions: <material assumptions or None>

### Steps
1. `<path>` — <specific change and reason>
2. `<path>` — <specific change and reason>

### Tests
- <test case and location>
- Commands: `<exact commands>`

### Acceptance criteria
- <observable criterion>

### Next skill
`<go-developer | devops-developer | angular-developer | angular-ui-developer | architecture-designer>` because <reason>.
```
