# Debugging and QA

Comes on top of `SKILL.md`, which always applies.

## When something fails

- **A failing test or a bug that our own work caused:** it is part of the work. Fix it as described under "The request" in `SKILL.md` without stopping to ask, and show the proof at the end. First check the fix against the original requirements:
  - No conflict: fix it and carry on.
  - A conflict that is easy to resolve: resolve it, and tell the user in a line.
  - Something that could do harm: stop, explain it to the user, and let the user decide.
- **A bug the user asked you specifically to handle:** first explain what breaks and why, with the log or test that shows it, and bring the options for a fix. The user decides.
- **Something worked and then broke:** find the last commit where it worked, compare it with the code now, and show the user which change broke it and the options to fix it.

## Following a flow through the system

When you look for a bug that crosses several parts of the system, or it isn't clear where a request or a message goes:

- **Work out the path first,** from the architecture, the diagrams and the code. Write it in its real order, for example: UI, server, message bus, the service that should get the message, and back to the UI. For each step: who sends, what, and who receives. Never guess a step; find it in the code.
- Mark every message that nobody sends or nobody receives.
- **Then follow one real action through the logs** along that path, and find the last step that worked and the first one that didn't.
- Change nothing on the way, except to add a log where one is missing.
- Show the user the path as a diagram, with the log line that proves each step, where it stops, and the options for a fix.

## Looking for bugs in an existing system (QA)

When the user asks you to find bugs in general, not to fix a known one:

- Ask two short questions first. How much to check: basic sanity, the UI only, or everything? May the checks change data, or only look?
- Skip those questions when the project runs in dev, it is already up, and the user said what to check (for example, bugs in the UI). Start checking; changing test data is allowed.
- A general request usually means find and report only. If it isn't clear whether the user wants fixes too, ask. Fix nothing until the user chooses what to fix.
- Report as in "many problems" under Reporting in `SKILL.md`: most serious first, with proof for each bug.
- Read the project's list of bugs (see "The backlog" in `SKILL.md`) before you start, so a known bug is not reported as new, and update it at the end.
