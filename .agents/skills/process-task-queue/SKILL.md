---
name: process-task-queue
description: Process pending task files in numerical order using the repository workflow, TDD, verification, and completion logging.
---

Process tasks in `docs/tasks/` in numerical order, one at a time, using the workflow in `.agent.md`.

For each task:

1. Run TDD: Red → Green → Refactor → Verification.
2. Update its status to `Completed`.
3. Add the Completion Log.

Continue to the next pending task as long as context permits.

Pause before context runs out and report where you stopped.
