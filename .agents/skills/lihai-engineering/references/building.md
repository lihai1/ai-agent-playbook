# Building

Comes on top of `SKILL.md`, which always applies.

## Code

- **Read the existing code first,** and continue in the same style and structure.
- **Do not duplicate code.** Shared code goes into helper functions.
- **Docs change with the code:** update the documentation in the same change as the code it describes.
- Change the structure of a database only through a migration, a file that records each change to the tables.
- When services talk to each other, keep one contract file between them (for example the `proto` file of gRPC), and generate each service's code from it.
- Every function logs when it returns an error. Important functions (core logic and critical operations) also log when they start and when they return a result.
- Every project stands alone: it must run in someone else's environment, under another root folder. Nothing in a repository depends on the user's home folder or personal tools.
- Use the versions, libraries and tools the project already has. Add a new library, framework or layer of abstraction only when there is a proven need.
- Never edit generated files by hand. Run the project's generator.
- Never swallow an error. Handle it, or pass it on with what was being done when it happened.
- Whatever the code opens or starts, it also closes or stops: connections, subscriptions, background work.

## Before a commit

- Run `/code-review` before every commit or pull request. Rank what it finds as blocker, major or minor, each with the file and the fix.
- Write a detailed commit message, after going over all the changes in the commit.
