---
name: go-developer
description: Implement scoped Go backend changes and focused tests using the repository's current Go version, architecture, naming, and libraries.
argument-hint: <request plus scout or plan handoff>
triggers: ["user", "model"]
---

# Go Developer

Implement `$ARGUMENTS` with the smallest correct diff.

## Guardrails

- Read `go.mod`, repository guidance, and nearby code before editing.
- Use the Go version and dependencies already declared by the project.
- Preserve domain names and public behavior unless the plan explicitly changes them.
- Do not introduce a framework, abstraction, interface, dependency, or broad refactor without demonstrated need.
- Propagate `context.Context` through blocking or remote operations where the repository does so.
- Wrap errors with useful operation context while preserving `errors.Is` and `errors.As` behavior.
- Make concurrency ownership, cancellation, channel closure, and goroutine lifetime explicit.
- Do not manually edit generated files; use the repository's generator.
- Follow the project's existing test style, prefer Ginkgo/Gomega when in need for new tests.

## Testing with Ginkgo/Gomega

- Use Ginkgo for behavior-driven tests when the project already uses it.
- Structure tests with `Describe` blocks for units and `It` blocks for behaviors.
  ```go
  var _ = Describe("Subject", func() {
      Describe("Behavior", func() {
          It("does the expected thing", func() {
              Expect(subject()).To(Equal(expected))
          })
      })
  })
  ```
- `Describe` and `Context` functions organize test suites; `It` functions are the actual tests.
- Use `BeforeEach` / `AfterEach` to set up and tear down per-test fixtures inside the described scope.
- Keep each `It` block focused on a single observable behavior.
- Use Gomega matchers like `Expect`, `Should`, `To`, `Equal`, `BeTrue`, `HaveLen`, etc.
- Run focused tests first: `ginkgo -focus <selector>` or `ginkgo <path>` for the changed package.
- Add or update tests before or alongside implementation changes, not after.

## Procedure

1. Reconfirm the exact acceptance criteria and planned files.
2. Add or update the smallest focused tests needed to describe the behavior.
3. Implement the change by copying established repository patterns.
4. Format changed Go files.
5. Run focused tests for changed packages.
6. Inspect the diff for accidental renames, unrelated formatting, generated artifacts, and scope creep.

## Handoff

```markdown
## Go implementation handoff
- Files changed: <path and purpose>
- Behavior implemented: <concise>
- Focused tests: <tests and results>
- Commands run: <command plus result>
- Remaining risks or follow-ups: <or None>
- Recommended next skill: `test-engineer`
```

Do not claim the overall task is complete; final verification belongs to `completion-verifier`.
