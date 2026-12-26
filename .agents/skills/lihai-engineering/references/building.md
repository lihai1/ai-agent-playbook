# Building

Comes on top of `SKILL.md`, which always applies.

## Code

- **Read the existing code first,** and continue in the same style and structure.
- **Do not duplicate code.** Shared code goes into helper functions.
- Use names that say what a thing does. When you rename or move code, its behaviour stays the same.
- Remove a dependency that your change left unused, from the code and from the container image. Report other unused ones to the user.
- **Docs change with the code:** update the documentation in the same change as the code it describes.
- Change the structure of a database only through a migration, a file that records each change to the tables.
- When services talk to each other, keep one contract file between them (for example the `proto` file of gRPC), and generate each service's code from it.
- Every function logs when it returns an error. Important functions (core logic and critical operations) also log when they start and when they return a result.
- When a request or a message passes from one part of the system to another, both sides log it: the sender logs what it sent and to whom, the receiver logs what it got and from whom. The logs alone then show the whole path.
- Every project stands alone: it must run in someone else's environment, under another root folder. Nothing in a repository depends on the user's home folder or personal tools.
- Use the versions, libraries and tools the project already has. Add a new library, framework or layer of abstraction only when there is a proven need.
- Never edit generated files by hand. Run the project's generator.
- Never swallow an error. Handle it, or pass it on with what was being done when it happened.
- Whatever the code opens or starts, it also closes or stops: connections, subscriptions, background work.

## A separate verifier, for a large feature

- After your own check, offer one verifier: an agent that didn't write the code and can't change it. It is another agent, so ask first.
- Give it the spec and the diff, not your reasoning or summary. Tell it to:
  - Assume each requirement is not met until the code, or a check it ran itself, proves it.
  - Check that each part is connected and works, not only that the file exists.
  - Report what is missing, what was added without being asked, and what the spec doesn't say but a user would expect.
  - Give the exact line and a concrete failure for every problem. Skip style. Finding nothing is fine.

## Before a commit

- Run `/code-review` before every commit or pull request. Rank what it finds as blocker, major or minor, each with the file and the fix.
- Write a detailed commit message, after going over all the changes in the commit.

## Things made again and again

The aim: the same request gives the same result, without working the steps out again.

- **Recognize it:** when the work makes something the user is likely to want made again or changed later, such as demo screenshots, generated pictures or a report, build this into the project as part of the work, without waiting to be asked twice.
- Look first for the project's own command and guide, and use them.
- If there are none, make them once, to fit that project:
  - **A script,** run by one `make` command, with everything that affects the result fixed: the data, the order, the sizes and the file names.
  - **A guide,** an `.md` file in the project's docs, next to the results: the settings, what each result shows and how it is made, and how to run it again.
  - **A line in `AGENTS.md`** with the command and a link to the guide.
- Asked for a change, change the script and the guide together, run it, and show the user the new result.
- When a step breaks or you find a better way, fix the script and the guide, so the next run starts from it.
- **Demo screenshots:** `make screenshots` walks through the running system in a fixed order, with a fixed screen size, language, theme, user and test data, and waits for each result to appear. It saves numbered pictures (`01-name.png`) in `docs/screenshots/`, next to the guide `SCREENSHOTS.md`.
