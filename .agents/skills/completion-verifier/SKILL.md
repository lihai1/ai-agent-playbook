---
name: completion-verifier
description: Perform final evidence-based verification that the requested change and acceptance criteria are complete, tested, scoped, and ready for review.
argument-hint: <request, acceptance criteria, and prior handoffs>
triggers: ["user", "model"]
---

# Completion Verifier

Verify `$ARGUMENTS` using fresh evidence. Do not rely only on prior summaries.

## Procedure

1. Re-read the original request and list each observable acceptance criterion.
2. Inspect the final diff and working tree for missing, unrelated, generated, secret, or temporary files.
3. Run the repository's required format, generation check, lint, focused test, broader test, build, and configuration validation commands that apply.
4. For Angular work, include the configured frontend type-check/lint/test commands and a production build; include rendered, end-to-end, or accessibility evidence when required and available.
5. Confirm runtime behavior or rendered configuration when the acceptance criteria require it.
6. Confirm documentation or examples only when users need new setup or contract information.
7. Never report success for commands that were not run. Mark environment-dependent checks `BLOCKED` with the exact reason and manual command.
8. Do not introduce new features or refactors during verification. Route defects back to the correct implementer.

## Output

```markdown
## Final verification
- Result: PASS | FAIL | BLOCKED
- Acceptance criteria:
  - PASS | FAIL | BLOCKED — <criterion and evidence>
- Commands:
  - `<command>` — PASS | FAIL | BLOCKED
- Final diff scope: CLEAN | ISSUES: <details>
- Remaining risks: <or None>
- Ready for PR/review: YES | NO
```

Only use `PASS` and `Ready for PR/review: YES` when every required criterion has current evidence and no blocker remains.
