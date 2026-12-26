# Keeping the rules up to date

Comes on top of `SKILL.md`, which always applies.

## Where a new guideline goes

- **True for every project:** it improves this skill. Follow "Changing this skill" below. When the current project needs it too, offer to refresh its `docs/agent/rules/`.
- **Relevant only to this project:** it improves that repository's `AGENTS.md`, and nothing changes here. Add it there right away and show the user the line. The commit still waits for approval.
- **Not clear which:** ask the user in one short question: only this project, or all of them?

## AGENTS.md

- Keep one `AGENTS.md` per repository as the single instructions file for every IDE and agent. Add what would save the next session effort.
- No file yet: offer the user to create it when you start work in the project, and let the user decide.
- New file: read the code first, then follow the structure of the user's other projects: what the project is, layout, `make` commands, services, API, database and environment variables (only those it has), conventions, gotchas. Write only what you found in the code.
- Existing file: keep its structure and text. Add what is missing, and correct a line when the code it describes changes.
- It must stand on its own, because not every session uses this skill. End it with these two sections if they are missing:

  ```markdown
  ## How to work here

  - The user makes the big decisions. Stay inside the request.
  - Work is spec driven: update the spec, diagrams and docs, get approval, then all the code, then the tests.
  - Tasks are in `docs/backlog/tasks.md` and bugs in `docs/backlog/bugs.md` (write here the project's real paths): read them before you start, add what you find or postpone, and update them when you finish.
  - When you look for a bug, first work out the path from the architecture: which service sends each request or message, which service it should reach, and what comes next, for example UI, server, message bus, service. Then follow it step by step in the logs. The flows are in `docs/FLOWS.md` (write here the project's real path).
  - Ask before every commit, merge and production change.
  - Keep secrets out of git. Never read or print their values.
  - Say "done" only after running it and showing proof. Never show something fake as real.
  - Never change an existing test unless the user asked for it and said why. The one exception is duplicate or overlapping tests: merge them into one scenario that keeps every input and every check, as strict as before, and show the user what was merged.
  - Read `docs/agent/rules/core.md` first, then only the file the work needs.

  ## Keeping this file up to date

  - When the user gives a lasting guideline for this project, corrects you, or asks for the same thing again, add it to this file.
  - When something took long work or a lot of thinking and you found a more efficient way, add that way here in one or two lines, without being asked, so the next session starts from it. Only a way that you ran and that worked.
  - When the work makes something the user is likely to want again, such as demo screenshots, add a script with one `make` command and a guide in the docs, and link them here. When a better way is found, improve them too.
  - When the code changes and a line here is no longer true, correct it in the same change.
  - Merge it with a similar rule if there is one, and remove what it replaces.
  - Show the user the exact line. The commit still waits for approval.
  - If it may hold for all projects, ask the user where it belongs.
  ```

- Create `docs/agent/rules/` if it is missing, as a copy of these rules: `core.md` from `SKILL.md`, and the files in `references/` except this one. Never edit the copy by hand. When it is out of date, offer to refresh it.
- Never mention this skill in a project's files: not in `AGENTS.md` and not in the copy.
- When the user asks for similar things more than once, save the pattern so later sessions do it unasked.

## Changing this skill

- Show one short line: the rule to add, change or remove, and what the user said that led to it. Change nothing before the user says yes.
- Keep it simple: merge into an existing rule when one covers it, and remove a rule that the new one replaces.
- Keep every rule general: true for any project, language or framework.
- Put a new rule in the `references/` file it belongs to. A rule that applies to all work goes in `SKILL.md`. A new file also gets its line in the list in `SKILL.md`.
- Work in the skill's own repository, `https://github.com/lihai1/ai-agent-playbook`, not in an installed copy. If the session is not open in it, clone it to a temporary folder. The skill is in `.agents/skills/lihai-engineering/`, and the overview pages for people are in `docs/lihai-engineering/`. If you can't reach the repository, say that the pages were not updated.
- Once the user approves a rule, update everything that shows it in the same change, without being asked: the overview pages in Hebrew (`overview.html`, `overview.md`) and in English (`overview.en.html`, `overview.en.md`), their pictures in `images/`, and the README if it is affected. They all say the same as the rules.
- On the overview pages, draw the new rule as part of the process it belongs to, not only as a line of text. Keep the style: little to read, everything open without clicking, soft green and blue.
- Make the pages with these steps, always the same way:
  1. Change the text or drawing in `overview.html` (Hebrew).
  2. Make the same change in the same place in `overview.en.html` (English).
  3. Run `python3 .agents/skills/lihai-engineering/scripts/build_overview.py` from the repository's root. It stops if the two pages differ in structure, and otherwise builds all the pictures. A new part of the page first needs its picture's line in both `.md` files.
  4. Look at each picture it lists as changed. If text is cut or there is empty space, set the height with `--height` and look again.
  5. Run it with `--check`. It must say that all the pictures are up to date.
- When you find a better way to make the pages, improve the script and these steps.
- Then show the user exactly what changed, only the change, as a diff with a translation into the user's language.
- Save the change to the skill in the user's Claude account, so every session gets the same version. If you can only edit a local copy, say that the change is not saved to the account yet.
