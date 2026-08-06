---
name: repo-scout
description: Inspect a repository without editing it and return the exact files, conventions, dependencies, and commands needed for a requested change.
argument-hint: <request and discovery goal>
triggers: ["user", "model"]
---

# Repository Scout

Investigate `$ARGUMENTS`. Do not edit files, install dependencies, or create commits.

## Procedure

1. Locate repository guidance such as `AGENTS.md`, `README`, `CONTRIBUTING`, Makefiles, CI workflows, and nearby implementation examples.
2. Identify the smallest set of files and packages relevant to the request.
3. Trace the existing behavior, configuration flow, public contracts, and tests far enough to avoid guessing.
4. Record the repository's actual build, generation, lint, test, and validation commands.
5. Identify compatibility, migration, security, concurrency, or generated-code constraints.
6. Prefer an existing pattern and name the exact example to copy.

## Output

```markdown
## Scout handoff
- Request: <normalized request>
- Relevant files: <paths with purpose>
- Existing pattern: <paths and concise explanation>
- Commands: <exact commands discovered>
- Constraints/risks: <concise list or None>
- Recommended next skill: <skill name and reason>
```

Every important claim must reference a file path. Keep the handoff focused; do not provide a generic repository summary.
