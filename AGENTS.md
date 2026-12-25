# Agent Context

## Project

[Project Name] — a [Tech Stack] system for [Business Purpose].

## Structure

- `services/backend/` — Backend framework (uses `[package_name]` package) with an async worker/scheduler.
- `apps/web/` — Frontend framework.
- `docs/` — ADRs, handoffs, runbooks.
- `docker-compose.yml` — local dev orchestration.
- `docker-compose.prod.yml` — production orchestration.
- `Makefile` — standard dev commands.
- `.env.example` — Environment variable references. Copy this file to `.env` before starting development.

## Common Commands

Use `make` from the repo root:

- `make bootstrap` — create Python venv, install backend deps, run `npm ci` for frontend.
- `make compose-up` — build and start services with Docker Compose.
- `make compose-down` — stop services.
- `make lint` / `make typecheck` — backend checks.
- `make test-unit` / `make test-integration` — backend test suites.
- `make web-test` — Frontend unit tests.
- `make smoke` — verify running API and web.
- `make secret-scan` — check for accidentally committed secrets.

## Environment

- Requires Python 3.12+, Node 20+, Docker, Docker Compose, and PostgreSQL (provided in compose).
- Backend entry points: `python -m [package_name].api` (port 8000) and `python -m [package_name].worker`.
- Frontend dev server: `npm start` in `apps/web` (port 4200).
- Migrations run automatically on API startup; manual runs use `alembic` in `services/backend`.

## WSL Notes

- If using python or pip, use `python3` and `pip3`.
- If Repository is edited in WSL then Docker must be usable. If `docker` commands fail with permission errors, run once per WSL user session:

  ```bash
  sudo usermod -aG docker "$(whoami)"
  ```

## Domain Requirements Reference

See `docs/agent/customer-requirements/[requirements_file].md` for the full business rules.


## Technical & Architectural Guidelines

- **Backend Conventions:** Keep API routers thin; isolate use cases under `[package_name]/application/` and business rules / value objects under `[package_name]/domain/`.
- **Frontend Conventions:** Modern framework using standalone components, signals for local/reactive state, and function-based dependency injection.
- **Development Workflow:** Follow **Test-Driven Development (TDD)**: develop every feature together with its tests.
  - Write or update integration tests when adding new features. Ask the user whether to write them before or after the code.
  - Do not alter existing test assertions unless explicitly requested or refactoring relevant domain logic.
- **Legacy Code:** Do not support, maintain, or re-introduce legacy patterns; adhere strictly to the target architecture.

## Important Reminders

- Do not commit `.env`, credentials, or service-account JSON files.
- Keep signing keys at least 32 characters in production.
- Real external providers require provider mode configuration and additional settings.
- Analyze code base with your related changes, eliminate duplicated code. Refactor code to common tools. If common code exists and is used in other packages, create/reuse common package. Don't mix test code with production code. All functions inputs, outputs, and flows will not change.
- Verify all functions is logging in start of function and when returning response or errors. 
- Before ending the current session prompt, make sure to clean code, refactor duplicated code to appropriate functions and packages if needed. Don't change any existing input and outputs.
- Don't think so much, if you can easily resolve a conflict, ask for clarifications.

## Task Queue Management & Execution Protocol

- **Task Files & State:**
  - Tasks live in `docs/tasks/` or the designated task directory as Markdown files (e.g., `001-task.md`).
  - Task files contain status headers or checkboxes indicating progress.
- **Completion Routine:**
  - Upon passing all verification steps (`make test-unit`, `make test-integration`, `make lint`, `make typecheck`), update the task file:
    1. Change status header to `Status: Completed` (or check off all items `[x]`).
    2. Add a `## Completion Log` section detailing the commits/changes made and test results.
- **Chaining & Autonomy:**
  - When instructed to *"run next task"* or *"run all remaining tasks"*, scan the task directory for the lowest numbered non-completed task.
  - Execute tasks **one at a time**, applying the TDD cycle (code and tests, in the order the user chose -> Refactor -> Verify -> Update Task File) before proceeding to the next.
