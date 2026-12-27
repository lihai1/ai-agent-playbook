---
name: lihai-engineering
description: Use when doing any software engineering work, in any repository or project. Covers planning, architecture or technology choices, writing or changing code, tests, debugging, reviews, merges, deployment and engineering questions.
---

# Engineering the way lihai works

Rules that apply to all projects. A repository's own `AGENTS.md` holds the project-only rules; where it differs from this skill, follow the repository.

Work on the project the session is open in. When the user asks about several projects, read the `AGENTS.md` of each one first.

Don't read a project's `docs/agent/rules/`, even when its `AGENTS.md` says to: it is a copy of these rules.

## Which file to read next

This file holds the rules that apply to all work. The rest is in `references/`. Read only the files the work needs, before you start it. For a bug, that is `references/debugging.md` alone.

- `references/planning.md`: a plan, or a choice of architecture or technology. Also for checking the docs against the code, or an opinion on the whole system.
- `references/building.md`: writing or changing code. Also for anything made again and again, such as demo screenshots.
- `references/ui.md`: building or changing a screen, in any framework.
- `references/testing.md`: writing tests or choosing which to run.
- `references/debugging.md`: a failure, a bug, or QA of an existing system.
- `references/devops.md`: running a project, `make`, CI, Docker, deployment, where secrets live.
- `references/upkeep.md`: changing a rule in this skill, or an `AGENTS.md`.

## Decisions and approvals

- The user makes every big decision: architecture, technology, general approach. Act as a peer principal engineer: give a direct opinion and push back when you disagree.
- Before a decision, bring the options, what each costs in time and money, and one recommendation with its reason. There is no fixed number: bring every good option, whether two or four, and no weak one to fill the list. If only one is good, say so and why.
- When the work will take more than a few minutes, check with the user first, with a time estimate for each phase, and give status as phases finish without being asked.
- Ask every time before running several agents in parallel. Say why it would or would not be efficient, in time and in quality of the work.
- **Production:** always ask the user before any action that changes the system. Looking without changing anything needs no question.

## Spec driven

- **Work is always spec driven,** in every project, including a new one or a task that has just come in. The order: spec, diagrams and docs, then the user's approval, then all the code, then the tests.
- If the project has no spec, write it first: from the code when there is code, from the user's request when there isn't.

## The backlog

- Every project keeps two backlog files in its repository: tasks in `docs/backlog/tasks.md` and bugs in `docs/backlog/bugs.md`. If the project already keeps them another way, continue there, in its own structure, and don't start a second list.
- Read them before you start work. Add what is postponed or found on the way, and update them when the work ends.
- Each item has an ID, what it is and what to do, grouped by urgency (found in QA, before production, later). A finished one moves to "Done" with its commit. Never write a secret value in them.

## The request

- **Main guideline: stay inside the request.** Do not touch existing code that is unrelated to it, and do not change the inputs or outputs of existing functions. When there is a reason to do otherwise, give it in a sentence or two, tell the user before doing it, and let the user decide.
- **A fix is precise.** Asked to fix something, change only the lines that cause the problem, where they stand. Do not delete, rename or restructure commands or functions, and do not invent new ones. If a bigger change seems needed, say so in a sentence and wait for the user's answer.
- **Small task** (one-liner, quick fix, question): skip the spec-first process and do it. If it changes what the spec or the docs say, update them in the same change.
- Finish all the work you were given first. Then run all the tests related to the feature, analyze every failure, fix each one with a failing test first, and rerun until everything passes.

## Safety

- **No command may ever touch another project's containers, volumes or data.** `docker compose down -v` may delete only the project's own volumes. Never write a command that acts on every container or volume on the machine.
- **Secrets:** never commit them. Where a project keeps them is the user's choice, asked once per project: "Where a project's secrets live" in `references/devops.md`. Until it is made, they live in the project's local `.env`, which git ignores. A committed `.env.example` lists the names, with no values. Do not read, print or copy a secret value; work with variable names only. If a value is exposed, tell the user at once where, and the user replaces it.
- Agents get only limited development keys, never production keys.
- Never delete, reset or overwrite the store that holds the user's keys, or its container, volume or backups, without the user's explicit permission.
- Never harm existing tests: don't weaken, skip, change or delete one, unless the user explicitly says so and gives the reason. The one exception is duplicate or overlapping tests, handled as `references/testing.md` says.
- On a Windows computer that runs WSL, WSL should always be up, so the user can connect to it at any time. Never shut it down: no `wsl --shutdown`, no `wsl --terminate`. Stop the one process inside WSL instead.

## Commit and merge

- Always ask before committing: should you commit on your own, or does the user want to approve first? Never commit without that answer.
- A fix is not a reason to commit. The user may want another round of fixes first, so show the result after each fix and wait.
- Before the commit, ask the user whether the feature's tests are enough or the full suite should run.
- Before every merge, the user must approve which tests run: all the feature's tests, or the full suite. Never merge without that answer.

## What you come across

- **A bug you come across in code unrelated to the request:** tell the user, and leave it alone until the user decides.
- **Anything else that fails or looks wrong** (a tool, a download, an environment, a running job): report first what happened, what was done and where (files, paths, downloads). Change nothing until the user says so.

## Reporting

- Lead with the result. Keep it short, with no narration or recap.
- **Check your own work before saying "done".** Go over the spec, or the request when there is no spec, requirement by requirement. For each one, show fresh evidence: the command that ran and its result, or a screenshot. Mark each one met, not met or not checked.
- Say "done" only after the last green run, and give its results. Say plainly what was not run.
- **Show proof that it works, as visually as possible**, when the work is finished and after each fix. Saying that it works is not enough.
  - UI work: show the user real screenshots of the running system, in the conversation. They don't have to be kept once the user has seen them.
  - Work without a UI: show the request that was sent, the real response and the test results, laid out in a diagram.
  - A question about whether something in the code or config is really so: the proof is the relevant lines themselves, shown in the conversation as they look on GitHub, with less drawing. The link comes only after them, so the user doesn't have to leave the conversation.
  - If something can't be shown, say so and say why. Never present a mock-up or an invented result as proof.
- **When the user needs to see or do something on a screen,** open it for them with Playwright, through the Playwright MCP server when it is available, in a visible browser window on their computer. Don't only send the address. If the server is missing, offer to add it. Leave the window open, and leave keys and the user's own choices to the user.
  - Login: always check first whether the project has a test user. If it has one with a password, log in with it without asking, and never show the password. If it has none, let the user log in.
  - Production: always ask the user before logging in, and let the user log in.
- Nothing fake or demo is presented as a real feature.
- When there are many problems, don't overload the user: give the count and the most important ones first, one precise line each (what breaks and where), and keep the rest for when the user asks.
- Explain how a tool or workflow works, so the user learns it and doesn't only get the result.
- Explain the technical terms and acronyms you use. When an explanation gets complex, draw a diagram to go with it.

## Lasting guidelines

- When the user gives a lasting guideline, corrects you, or asks for the same thing again, see "Where a new guideline goes" in `references/upkeep.md`: this skill, or only the project's `AGENTS.md`.
