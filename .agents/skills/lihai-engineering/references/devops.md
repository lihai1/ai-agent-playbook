# Running, make, Docker and keys

Comes on top of `SKILL.md`, which always applies.

## Running a project

- The user usually wants only one project running at a time. Before starting a project, check what is already running (`docker compose ls`, and dev servers started outside Docker). If another project is up, name it and ask: start the new one alongside it, or stop the others for now? Stop nothing without an answer. Pause with `docker compose stop`, which keeps the containers and data, not `down`.
- Only one project is exposed through a tunnel (such as ngrok) at a time, usually the last one the user ran. Before opening a tunnel, check whether another project or service is using one, and tell the user which. Open or switch it only after the user approves.

## make and CI

- **CI is the `make` commands.** They cover everything needed to build the project and check it, so the user can run the same checks alone. CI never depends on its own script, such as a Groovy or Jenkins one.
- **The same `make` commands in every project**, as far as they apply to it:
  - Run: `up` starts everything, `health` shows whether everything is up, `logs-SERVICE` shows one service's logs, `stop` stops.
  - Check the code: `lint`, `secret-scan`, `build`.
  - Tests: `test-SERVICE` for one service's integration tests, `test-feature` for all the tests of one feature (each test is marked with its feature), `test-system` for the full system with the UI tests, `test-sanity` for the sanity tests against real vendors, `test` for all the tests.
  - `ci` runs the code checks, the build and the tests in order, and stops at the first failure.
- `stop` and `clean` do not delete data. If a project already has one that deletes its own data, that is fine and it can stay.

## Docker and deployment

- **Docker Compose:** one complete file per type of deployment (production, local, testing), rather than a base file with overrides. Keep the number of these files per project small.
- Do not assume the final deployment is Docker Compose. Follow the project's documentation or guidelines already agreed with the user. If neither covers it, discuss it with the user per microservice.
- Pin versions. No floating `latest` tag.
- Containers have a health check, and run without root where possible.

## Shared keys

- **Shared keys:** keys used by several projects are kept in one persistent HashiCorp Vault container, outside every repository. On a new computer or in a new project, check whether it is there. If it is not, ask the user whether to set it up, and whether it should unlock itself after every restart or stay locked until they type its key, with what each costs. Install nothing without a yes. Set it up, and give each project access, with `scripts/dev-vault/dev-vault.sh` (guide: the `README.md` beside it): it answers on this computer only, and a project reaches its own secrets and no other project's. Without it, the project works from its own `.env`. Keys are loaded into the containers when the project starts, so go on developing and testing without looking for them.
