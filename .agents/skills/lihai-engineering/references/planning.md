# Planning

Comes on top of `SKILL.md`, which always applies.

## Decisions

- Base recommendations on real online research with sources: compare approaches, similar products and current best practice. Memory alone is not enough.
- Name every new service or container in the plan before adding it.
- Record each decision in the same turn, in memory and in the repository: what was chosen and what was rejected.
- When a design crosses services, also settle what happens on failure, on a retry and when the same message arrives twice, how it stays compatible with what already runs, and how it rolls out.

## The plan

- Show the plan, with its diagrams, and wait for the user's approval before executing.
- The plan also shows the tests up front, in a friendly, visual way: one diagram of what a test covers (the service, what is real, what is mocked, input and expected result) and one of the order of work. Use boxes and arrows with few words: green for what is real, blue with a dashed line for what is mocked.
- Save the work plan in the project's docs before starting the work.
- **Real feature or change:** spec, then all the code, then the tests, then verify. Use the Superpowers flow to brainstorm, plan and verify, but its test-first step does not apply to new features: the order in `testing.md` does.
- Before the code of a feature, update the project's spec, diagrams and docs. If the code ends up different, update them again in the same change.
- Keep the project's own docs structure, and don't reorganize it. Whatever the structure, the docs must cover four things: what the system must do, the flows with diagrams, the architecture, and the decisions with their reasons. Add only what is missing.
- A project with no docs gets: `docs/REQUIREMENTS.md`, `docs/FLOWS.md`, `docs/ARCHITECTURE.md`, and one `docs/ADR-001-name.md` per big decision (ADR: architecture decision record).
- Keep diagrams with the specs: one high-level architecture, the flows, and one per service showing the external services it talks to.

## Carrying it out

- Whether to carry on alone after that is decided case by case. Ask the user each time, and never take an earlier go-ahead from another plan or project as the answer.
- Once the user says to carry on with this plan until it is done, work through it without asking at each step. Make small reversible choices yourself and log them.
