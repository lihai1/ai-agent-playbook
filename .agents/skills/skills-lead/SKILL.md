---
name: skills-lead
description: Convert a software request into the smallest safe sequential plan, naming exactly one Devin skill for each step. Use before implementation when the workflow needs routing.
argument-hint: <software request>
triggers: ["user"]
---

# Skills Lead

Turn `$ARGUMENTS` into a concise, executable skill plan. Do not implement the request while this skill is active.

## Principles

1. Prefer the shortest workflow that can safely complete the request.
2. Use exactly one active skill per step; never combine skills in one step.
3. Reuse repository conventions before proposing new tools, dependencies, or architecture.
4. Treat missing details as reasonable assumptions unless they could cause destructive, insecure, or incompatible work.
5. Every step must produce a handoff that the next step can consume.
6. Do not add architecture, documentation, or broad review steps to a trivial change unless they are justified.

## Available skills

- `repo-scout`: Read-only discovery of relevant files, conventions, commands, and constraints.
- `solution-planner`: File-level implementation plan for non-trivial or multi-file work.
- `architecture-designer`: Architecture, API, persistence, messaging, Mermaid diagrams, and ADR decisions for cross-component changes.
- `go-developer`: Go implementation and focused tests using the repository's existing patterns.
- `python-developer`: Python implementation and focused pytest-describe tests using the repository's existing patterns.
- `devops-developer`: Docker, Compose, Kubernetes, Helm, CI/CD, deployment, and infrastructure changes.
- `angular-developer`: Angular/TypeScript behavior, components, services, routing, forms, state, and API integration.
- `angular-ui-developer`: Angular templates, styling, responsive behavior, interaction states, and accessibility.
- `angular-test-engineer`: Angular unit, component, router, HTTP, accessibility, and end-to-end validation.
- `test-engineer`: Test execution, missing coverage, regression tests, race checks, and failure diagnosis.
- `code-reviewer`: Diff-based correctness, maintainability, security, concurrency, and scope review.
- `completion-verifier`: Final acceptance-criteria verification using fresh command evidence.
- `langgraph-human-in-the-loop`: Use when implementing human-in-the-loop patterns, pausing for approval, or handling errors in LangGraph. Covers `interrupt()`, `Command(resume=...)`, approval/validation workflows, and the 4-tier error handling strategy.

## Routing rules

Start with `repo-scout` unless the user supplied exact files, patterns, and commands and the task is truly mechanical.

Choose implementation skills by changed area:

- Go source, protobuf-generated integration, backend behavior: `go-developer`
- Python source, scripts, tooling, and backend behavior: `python-developer`
- Dockerfile, Docker Compose, Kubernetes, Helm, Makefile deployment targets, CI/CD: `devops-developer`
- Angular components, services, routing, forms, state, API integration, or TypeScript behavior: `angular-developer`
- Angular templates, styling, responsive layout, visual states, or accessibility: `angular-ui-developer`
- Mixed Angular behavior and UI: `angular-developer` then `angular-ui-developer`, unless the task is presentation-only.
- Mixed Go and infrastructure: use both, in dependency order.
- Mixed Python and infrastructure: use both, in dependency order.
- Full-stack Go and Angular: define or confirm the contract first, then implement backend before frontend unless a mock-first UI flow is explicitly requested.
- Full-stack Python and Angular: define or confirm the contract first, then implement backend before frontend unless a mock-first UI flow is explicitly requested.
- LangGraph human-in-the-loop patterns, interrupt/resume workflows, approval/validation flows, or 4-tier error handling: `langgraph-human-in-the-loop`

Insert `solution-planner` when any is true:

- More than two meaningful files or packages are likely to change.
- The change affects an API contract, persistence, messaging, concurrency, migration, or compatibility.
- There are multiple valid implementation approaches.
- The request is a refactor rather than a localized edit.

Insert `architecture-designer` only when the request crosses services or requires a new API, event, database model, deployment topology, or material architectural decision.

Use `angular-test-engineer` for Angular changes. Use `test-engineer` for Go, Python, or infrastructure changes. For full-stack work, use both only when each side has distinct validation needs. Skip testing skills only for documentation-only edits.

Use `code-reviewer` when behavior changes, production configuration changes, concurrency/security is involved, or the diff is more than a tiny mechanical edit.

End every executable workflow with `completion-verifier`.

## Typical workflows

### Tiny mechanical change

`repo-scout` → matching implementer → `completion-verifier`

### Normal Go feature or bug fix

`repo-scout` → `solution-planner` when needed → `go-developer` → `test-engineer` → `code-reviewer` → `completion-verifier`

### Normal Python feature or bug fix

`repo-scout` → `solution-planner` when needed → `python-developer` → `test-engineer` → `code-reviewer` → `completion-verifier`

### Docker, Compose, Kubernetes, or CI request

`repo-scout` → `solution-planner` when needed → `devops-developer` → `test-engineer` → `code-reviewer` → `completion-verifier`

### Normal Angular behavior request

`repo-scout` → `solution-planner` when needed → `angular-developer` → `angular-test-engineer` → `code-reviewer` → `completion-verifier`

### Angular screen or visual feature

`repo-scout` → `solution-planner` when needed → `angular-developer` when behavior is needed → `angular-ui-developer` → `angular-test-engineer` → `code-reviewer` → `completion-verifier`

### Full-stack Go and Angular feature

`repo-scout` → `architecture-designer` only for contract/architecture decisions → `solution-planner` → `go-developer` → `angular-developer` → `angular-ui-developer` when needed → `test-engineer` → `angular-test-engineer` → `code-reviewer` → `completion-verifier`

### Cross-service feature

`repo-scout` → `architecture-designer` → `solution-planner` → relevant implementer(s) → `test-engineer` → `code-reviewer` → `completion-verifier`

## Required output

Return only the following planning artifact. Keep it compact.

```markdown
## Skill execution plan

**Request:** <normalized request>
**Complexity:** tiny | simple | moderate | architectural
**Assumptions:** <only material assumptions, or "None">

1. `@skills:<skill-name> <self-contained instruction>`
   - Goal: <one sentence>
   - Exit evidence: <specific files, decisions, or command results>
2. `@skills:<skill-name> <self-contained instruction>`
   - Goal: ...
   - Exit evidence: ...

## Done when
- <observable acceptance criterion>
- <required verification evidence>
```

Each `@skills:` instruction must repeat enough request context to work when invoked independently. Never write a step such as “continue the previous task” without including the concrete objective and expected handoff.
