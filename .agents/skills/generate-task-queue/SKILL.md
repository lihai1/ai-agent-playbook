---
name: generate-task-queue
description: Audit the workspace and existing task queue against a provided plan, update pending task files when requirements change, and create new structured task files only for distinct remaining work.
argument-hint: <plan-file-path>
---

The authoritative plan input for this run is do tasks for `$ARGUMENTS`. Read that plan first, use its exact path as the `Plan` value and its exact matching section as the `Section` value in every generated task’s `Original Plan Reference`; if the plan cannot be read, stop without generating tasks.

Act as a Principal AI Systems Engineer. Perform a comprehensive audit of the workspace—comparing our documentation and requirements against the existing codebase—and generate structured task specification files inside docs/tasks/ for all remaining, unmapped, or incomplete work.

---

### Step 1: Deep Repository Discovery & Context Synthesis
Thoroughly inspect and synthesize context across the following three dimensions:

1. **System & Agent Standards:**
   - Read AGENTS.md (and README.md if present) for architectural standards, environment configuration, TDD workflows, and stack conventions.
2. **Business Domain & Architecture (Ground Truth):**
   - Read all requirement specifications inside docs/agent/customer-requirements/ (or equivalent domain spec files).
   - Read all Architecture Decision Records (ADRs), handoffs, runbooks, and diagrams inside docs/ (e.g., C4 models, Mermaid diagrams, API specs).
3. **Existing Implementation Audit:**
   - Inspect the current source code in services/backend/ and apps/web/.
   - Inspect existing tests in tests/ to evaluate current code coverage and verified behavior.

### Step 1.5: Existing Task Reconciliation

Read all files in `docs/tasks/` before generating tasks.

For each `Pending` task:
- update it when the latest requirements still belong to the same objective;
- leave it unchanged when still accurate;
- mark it `Superseded` when replaced;
- mark it `Completed` only when implementation and verification are confirmed.

Create a new task only for distinct work not already covered.

Prefer self-contained tasks. Add dependencies only when technically required.

---

### Step 2: Gap Analysis & Remaining Scope Identification
Perform a comparative analysis between the **Ground Truth Documentation** and the **Existing Implementation**:
- **Fully Implemented:** Modules/services that exist, follow project standards, and have passing tests $\rightarrow$ *Do not generate redundant tasks for these.*
- **Partially Implemented:** Modules with missing edge cases, incomplete provider integrations, or unwritten tests $\rightarrow$ *Flag for completion tasks.*
- **Missing / Unimplemented:** Business requirements, domain services, worker flows, or UI components described in docs/diagrams that have no code yet $\rightarrow$ *Flag for new feature tasks.*

---

### Step 3: Deliverable Generation (docs/tasks/)
Create `docs/tasks/` if missing. Reconcile and update existing task files first, then create sequential new task files (e.g., 001-<task-name>.md, 002-<task-name>.md) specifically for the **remaining work required to complete the system**.

Use the following standardized format for **each** generated task file:

```markdown
# Task [00X]: [Task Title]

**Status:** [Pending | Completed | Superseded]
**Blocked By:** `[Exact task filename(s)]` or `None`
**Supersedes:** `[Exact task filename(s)]` or `None`
**Superseded By:** `[Exact task filename(s)]` or `None`
**Updated Existing Task:** `[Yes | No]`

## 📎 Original Plan Reference
- **Plan:** `[Exact path to the originating plan or requirements document]`
- **Section:** [Exact part, section number, and section title]
- **Plan current state:** [Precise description of the missing, incomplete, skipped, or previously fixed behavior identified in the plan and codebase.]
- **Plan changes required:**
  - [Exact required change.]
  - [Exact required change.]
  - [Add additional changes without removing relevant plan requirements.]
- **Plan file targets:**
  - `[File path specified by the original plan.]`
  - `[Additional original plan file target, when applicable.]`
- **Governing constraints:** [Preserve all relevant TDD, `Decimal`, idempotency, golden-file, security, compatibility, and system-completion constraints.]

## 🎯 Objective
[High-level summary of the missing or partially implemented feature or service layer and its expected final behavior.]

## 📊 Gap Analysis Status
- **Current State:** [Evidence-based description of what currently exists in the codebase, including relevant classes, methods, fields, tests, and missing behavior.]
- **Target State:** [Exact implementation state required to satisfy the documentation and business requirements.]

## 📜 Business & Technical Requirements
- [Exact business or technical requirement.]
- [Exact method, entity, field, relationship, formula, matching rule, normalization rule, or integration flow.]
- [Expected behavior for relevant edge cases, invalid inputs, idempotency, and persistence.]
- [Add all remaining requirements without replacing them with generic summaries.]

## 🏗️ Architecture & File Targets
- **Target Implementation File(s):**
  - `[Exact repository-relative implementation file path.]`
  - `[Additional implementation file path, when required.]`
- **Target Test File(s):**
  - `[Exact repository-relative unit test file path.]`
  - `[Exact repository-relative integration test or test-resource path, when required.]`
- **Runtime Dependencies:** [Required modules, services, or `None`]

## 🧪 TDD & Acceptance Criteria
- [ ] **Red Phase:** [List the specific tests to add, including concrete test names or scenarios, and verify that they fail before implementation.]
- [ ] **Green Phase:** [Describe the exact implementation required to make the tests pass.]
- [ ] **Refactor & Verification:** Run `make test-unit`, `make test-integration`, `make lint`, and `make typecheck`; record the actual results.

Use `- [x]` instead of `- [ ]` only when that phase has already been implemented and verified.

Preserve concrete test names, implementation details, commands, test counts, and results.

Set `**Status:** Completed` only when all required implementation and verification are confirmed. Use `Superseded` only when replaced by another task; otherwise use `Pending`.

## 📝 Completion Log

- **Implementation files:**
  - [Exact modified implementation file, or leave empty for pending work.]
- **Test files:**
  - [Exact modified test or test-resource file, or leave empty for pending work.]
- **Key changes:**
  - [Concrete implemented change, or leave empty for pending work.]
- **Verification results:**
  - [`make test-unit` — actual result and test count.]
  - [`make test-integration` — actual result and test count.]
  - [`make lint` — actual result.]
  - [`make typecheck` — actual result.]
```
