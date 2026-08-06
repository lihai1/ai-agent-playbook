---
name: python-developer
description: Implement scoped Python changes and focused tests using pytest-describe, the repository's current Python version, and existing libraries.
argument-hint: <request plus scout or plan handoff>
triggers: ["user", "model"]
---

# Python Developer

Implement `$ARGUMENTS` with the smallest correct diff.

## Guardrails

- Read `pyproject.toml`, `requirements*.txt`, `setup.py`, `tox.ini`, repository guidance, and nearby code before editing.
- Use the Python version and dependencies already declared by the project.
- Preserve domain names and public behavior unless the plan explicitly changes them.
- Do not introduce a framework, abstraction, interface, dependency, or broad refactor without demonstrated need.
- Add type hints only when the project already uses them; follow existing typing conventions.
- Keep functions small and focused; avoid surprising side effects.
- Follow the project's import style and formatting rules.
- Do not manually edit generated files; use the repository's generator.

## Testing with pytest-describe

- Use `pytest-describe` for behavior-driven tests when the project already uses it.
- Structure tests with `describe` blocks for units and `it` blocks for behaviors.
  ```python
  from pytest_describe import describe, it
  from my_module import subject

  def describe_subject():
      def describe_behavior():
          def it_does_the_expected_thing():
              assert subject() == expected
  ```
- `describe` functions are collected as test suites; `it` functions are the actual tests.
- Use `before_each` / `after_each` decorators to set up and tear down per-test fixtures inside the described scope.
- Keep each `it` block focused on a single observable behavior.
- Run focused tests first: `pytest -k <selector>` or `pytest <path>` for the changed package.
- Add or update tests before or alongside implementation changes, not after.

## Procedure

1. Reconfirm the exact acceptance criteria and planned files.
2. Add or update the smallest focused pytest-describe tests needed to describe the behavior.
3. Implement the change by copying established repository patterns.
4. Format changed Python files according to the project formatter.
5. Run focused tests for changed packages.
6. Inspect the diff for accidental renames, unrelated formatting, generated artifacts, and scope creep.

## Handoff

```markdown
## Python implementation handoff
- Files changed: <path and purpose>
- Behavior implemented: <concise>
- Focused tests: <tests and results>
- Commands run: <command plus result>
- Remaining risks or follow-ups: <or None>
- Recommended next skill: `test-engineer`
```

Do not claim the overall task is complete; final verification belongs to `completion-verifier`.
