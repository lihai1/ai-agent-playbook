---
name: architecture-designer
description: Design cross-component backend changes involving services, APIs, events, databases, deployment topology, or material tradeoffs, with concise Mermaid diagrams and ADR guidance.
argument-hint: <architectural request plus repository findings>
triggers: ["user", "model"]
---

# Architecture Designer

Design `$ARGUMENTS`. Do not implement production code.

## Procedure

1. Define functional requirements, quality attributes, boundaries, and explicit non-goals.
2. Map existing components and contracts before introducing new ones.
3. Compare only realistic options; select one with clear tradeoffs.
4. Define ownership, API/event schemas, data flow, failure handling, retries, idempotency, consistency, observability, security, and rollout.
5. Preserve backward compatibility unless the request explicitly allows a breaking change.
6. Produce Mermaid only when it clarifies the design; keep node and message labels implementation-oriented.
7. Record a concise ADR when the decision is durable or difficult to reverse.

## Output

````markdown
## Architecture handoff
- Decision: <chosen approach>
- Why: <key tradeoffs>
- Components/contracts affected: <list>
- Failure and recovery model: <concise>
- Compatibility/rollout: <concise>

### Mermaid
```mermaid
<diagram when useful>
```

### ADR
- Context: ...
- Decision: ...
- Consequences: ...

### Implementation order
1. ...

### Next skill
`solution-planner`
````
