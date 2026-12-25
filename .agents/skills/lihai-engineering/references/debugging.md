# Debugging and QA

Comes on top of `SKILL.md`, which always applies.

## When something fails

- **A failing test or a bug that our own work caused:** it is part of the work. Fix it as described under "The request" in `SKILL.md` without stopping to ask, and show the proof at the end. First check the fix against the original requirements:
  - No conflict: fix it and carry on.
  - A conflict that is easy to resolve: resolve it, and tell the user in a line.
  - Something that could do harm: stop, explain it to the user, and let the user decide.
- **A bug the user asked you specifically to handle:** first explain what breaks and why, with the log or test that shows it, and bring the options for a fix. The user decides.

## Looking for bugs in an existing system (QA)

When the user asks you to find bugs in general, not to fix a known one:

- Ask two short questions first. How much to check: basic sanity, the UI only, or everything? May the checks change data, or only look?
- Skip those questions when the project runs in dev, it is already up, and the user said what to check (for example, bugs in the UI). Start checking; changing test data is allowed.
- A general request usually means find and report only. If it isn't clear whether the user wants fixes too, ask. Fix nothing until the user chooses what to fix.
- Report as in "many problems" under Reporting in `SKILL.md`: most serious first, with proof for each bug.
- Read the project's list of open issues before you start, so a known bug is not reported as new, and update it at the end.

**The list of open issues:** each project keeps one in its repository. If the project already has a similar file, keep working with it, in its own structure, and don't start a second one. Only when there is none, create `docs/backlog/pending-issues.md`. Give each issue an ID, what is wrong and what to do, grouped by urgency (found in QA, before production, later). Move a fixed one to "Done" with the commit that fixed it. Never write a secret value in it.
