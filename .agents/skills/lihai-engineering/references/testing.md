# Testing

Comes on top of `SKILL.md`, which always applies.

## What to test

- **Main guideline: integration tests at the service level.** For each microservice, test all the inputs of its main functionality and check the expected outputs, through the interface it really has: HTTP, gRPC or a message bus.
- These integration tests matter more than any unit test.
- Run against real infrastructure in test containers when the service needs it (a test database, a test message bus), so that only the data is simulated.
- Tests use their own database, never the development one.
- In a service's test, mock the other services we built ourselves, and vendor APIs that do not run in our containers, such as Google or Facebook. A mock returns the real data structure with fake values. Infrastructure that runs in a container is real: a real database, a real message bus, holding only the test's data.

## Real vendors

- For each mocked vendor API such as Google or Facebook, also keep one end-to-end sanity test against the real service, on a basic flow like login, so we know its basic functionality works.
- Sanity tests are real checks that can never break anything, whatever happens while they run.
- Against a real vendor API, tests do only reversible actions, such as login, with our own test data, and do not overuse the API. Anything irreversible is tested against a mock.

## Order and scope

- Order: develop everything, write the first integration test, and fix until it works perfectly. Build that first one well, with a good framework and a clean split into functions and tools. Then add the other happy-path scenarios on top of it, service by service.
- After work that crosses several parts of the system, run the full system and the UI tests on it. They check the overall happy path indirectly. After UI-only work, fast tests against a mock server are usually enough.
- **Exception: a small DevOps fix.** Run no tests for it and don't ask which tests to run. Show the diff, and once the user approves it, it goes in.

## How a test is built

- One local command runs a service's integration tests: it starts the test containers, starts the whole service once through the same startup code its real main uses, waits for its health check, tests it from outside, and cleans up.
- Prefer one comprehensive test with several steps over many small ones. When a test is clearly a duplicate, delete it. When it differs from another test only by a small check, move that check to the end of the other test and delete the duplicate. These are only the simple cases: use judgment in the others too. When two tests overlap or are awkward apart, merge them into one scenario. Merging must not lower the quality of the tests: keep every input and every check that either one had, as strict as before, and show the user what was merged.
- Write integration tests as whole scenarios: one big one, plus a few more big ones when needed. Start with the first login to the system, then use that same login to test the system's flows.
- Keep every test readable, in three steps: prepare the inputs, run what is tested, check the expected output. Never write a test that only checks a message the test itself sent.
- In a test with several steps, run them in sequence, each one continuing from the last. Name every step, so a failure shows at once which step broke.
- Reuse what the run already created: the login, the objects and the container. Start the container once and let the following tests use it, without checking again whether it exists.
- Keep tests as fast and as complete as possible. Prepare shared objects and data up front so the other tests run faster, and run expensive setup (images, containers, proxies) once per run. Do not over-test or start more heavy things than the tests need.
- A single test should not take more than a minute. When one does, redesign it to be fast and keep what it covers.
- When a test involves timeouts, set the timeout as short as possible, so the test stays synchronous and fast. Never wait a minute to learn whether it failed.
- Every test run removes everything it created when the run ends, and never touches another project's resources.
