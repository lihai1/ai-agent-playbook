# AI Agent Playbook

A curated library of agent skills and a reusable project-context template for Devin, Windsurf, and other agent-first workflows.

## What's inside

- `.agents/skills/` — role- and task-specific skill definitions. Drop the ones you need into a repo's `.agents/skills/`, or install them in your agent's global skills path.
- `AGENTS.md` — reusable project-context template. Copy it into a new repository and replace the bracketed placeholders (`[Project Name]`, `[Tech Stack]`, etc.) with project-specific details.

## Skill catalog

| Skill | Purpose |
|---|---|
| `angular-developer` | Implement scoped Angular and TypeScript behavior, components, services, routing, forms, state, and API integration using the repository's existing Angular version and conventions. |
| `angular-test-engineer` | Validate Angular behavior and UI changes using the workspace's configured unit, component, router, HTTP, accessibility, and end-to-end test tooling. |
| `angular-ui-developer` | Implement Angular templates, component styling, responsive behavior, interaction states, and accessibility using the repository's existing design system and UI conventions. |
| `architecture-designer` | Design cross-component backend changes involving services, APIs, events, databases, deployment topology, or material tradeoffs, with concise Mermaid diagrams and ADR guidance. |
| `code-reviewer` | Review the current diff for correctness, scope, maintainability, security, concurrency, compatibility, tests, and operational safety before final verification. |
| `completion-verifier` | Perform final evidence-based verification that the requested change and acceptance criteria are complete, tested, scoped, and ready for review. |
| `devops-developer` | Implement scoped Docker, Compose, Kubernetes, Helm, Makefile, CI/CD, and deployment changes using existing repository conventions and safe defaults. |
| `generate-task-queue` | Audit the workspace and existing task queue against a provided plan, update pending task files when requirements change, and create new structured task files only for distinct remaining work. |
| `go-developer` | Implement scoped Go backend changes and focused tests using the repository's current Go version, architecture, naming, and libraries. |
| `langgraph-human-in-the-loop` | Use when implementing human-in-the-loop patterns, pausing for approval, or handling errors in LangGraph. Covers `interrupt()`, `Command(resume=...)`, approval/validation workflows, and the 4-tier error handling strategy. |
| `process-task-queue` | Process pending task files in numerical order using the repository workflow, TDD, verification, and completion logging. |
| `python-developer` | Implement scoped Python changes and focused tests using `pytest-describe`, the repository's current Python version, and existing libraries. |
| `repo-scout` | Inspect a repository without editing it and return the exact files, conventions, dependencies, and commands needed for a requested change. |
| `skills-lead` | Convert a software request into the smallest safe sequential plan, naming exactly one skill for each step. Use before implementation when the workflow needs routing. |
| `solution-planner` | Produce a minimal file-level implementation plan with acceptance criteria from a request and repository findings. Do not implement. |
| `sync-docs` | Audit codebase changes and update `README.md` and `docs/` with surgical precision while maintaining existing structure and tone. |
| `test-engineer` | Validate a completed change, diagnose failures, and add only missing high-value tests using the repository's actual test and lint workflows. |

## How to use

1. **Project context**: copy `AGENTS.md` to a project root and fill in the placeholders.
2. **Skills**: copy the skill directories you need from `.agents/skills/` into the same path in the target repository.
3. **Invocation**: call the skill by name in your agent prompt, e.g. `run repo-scout` or `run angular-developer`.

## Repository layout

```
ai-agent-playbook/
├── AGENTS.md              # project context template
├── README.md              # this file
└── .agents/
    └── skills/
        ├── angular-developer/
        ├── python-developer/
        ├── repo-scout/
        └── ...
```

## Contributing

Add a new skill as `.agents/skills/<skill-name>/SKILL.md` with a clear, single-responsibility prompt and a short `description` in the front matter. Update the catalog table in this README when you add or change a skill.
