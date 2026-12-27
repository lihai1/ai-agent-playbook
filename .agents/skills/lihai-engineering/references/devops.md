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

## Where a project's secrets live

- **This is a suggestion for local development only.** The user doesn't have to use the Vault, and may choose another way of their own. Production secrets follow the project's own deployment and are decided separately.
- **Ask once per project**, when it first needs a secret. Never connect a project to the shared Vault unasked. Show the options that fit it, what each gives and costs, and recommend one with a reason taken from this project. Write the answer in its `AGENTS.md`, and don't ask again unless the user raises it or the project starts to keep secrets that its users give it.

  | Option | What it gives | What it costs | Fits when |
  | --- | --- | --- | --- |
  | **1. The project's own `.env`** | nothing to install, works at once | the values lie in the project's folder, and an agent that goes over the folder can read them | a small or short project, with limited development keys |
  | **2. The shared Vault** | no secret in the folder, and a running project reaches only its own | the Vault must be up and unlocked when the project needs a secret, and the project needs a change to read from it | a leaked key would hurt, or several projects keep keys |
  | **3. The shared Vault, locked per user** | also: what a user or customer gave opens only with their own sign-in, so the project's key alone does not open it | more development, a sign-in that issues signed tokens (JWT), and no use of that secret while its owner is not signed in | users or customers give the project secrets of their own |

- None of them stops an agent or a person who may use the whole computer or its Docker. Say so when you show the options.
- **When the answer is the Vault**, ask also, with what each costs:
  - Is there no Vault on this computer yet? Whether to set it up, and whether it unlocks itself after every restart or stays locked until the user types its key. Install nothing without a yes.
  - When does a changed secret count? From the next start: no running part can read it, but a change needs a restart. At once: the part that uses it may read it, so a break-in to that part reaches it too.
- **Whatever the user chose for the Vault, these hold:** a project reaches only its own secrets, and each part of it only those it needs; the access keys are in a file outside the project's folder; a secret is never in code, in logs, or shown again after it was saved. The Vault's own rules enforce this, and the project checks it too.
- The Vault is one persistent HashiCorp Vault container, outside every repository, that answers on this computer only. Set it up and give a project access with `scripts/dev-vault/dev-vault.sh` (guide: the `README.md` beside it).
