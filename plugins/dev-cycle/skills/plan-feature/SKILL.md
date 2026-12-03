---
name: plan-feature
description: >-
  Plan a new feature or a change of existing behaviour as repository documentation: an
  umbrella workflow (01-workflow.md) with target model and invariants, an impact map, and a
  dependency-ordered task sequence (02-task-sequence.md) with TNN tasks and PNN proof points.
  Use when asked to plan, decompose or design a feature, cycle or bundle («спланируй фичу»,
  «разложи на задачи», «нужен план цикла», «workflow и task sequence», "plan feature").
argument-hint: "<feature or change> [workflow|sequence|all]"
disable-model-invocation: true
user-invocable: false
metadata:
  contract: ../task-layout/SKILL.md
---

# Plan a feature or a behaviour change

Planning model:

```text
umbrella workflow → impact map → dependency graph → small tasks → proof points
```

Output: documents in one feature bundle `<tasks_root>/<domain>/<feature-slug>/`:
`01-workflow.md` (target behaviour and model) and `02-task-sequence.md` (dependency graph
and task catalogue). Templates: [`references/workflow-template.md`](references/workflow-template.md),
[`references/task-sequence-template.md`](references/task-sequence-template.md). A process
diagram in either document follows
[`references/process-diagram-convention.md`](references/process-diagram-convention.md). Layout, IDs,
readiness, project profile: [`task-layout`](../task-layout/SKILL.md).
Separate task files only on request, via `write-task`.

Second argument limits the output: `workflow` (only `01`), `sequence` (only `02`, the
workflow must exist), `all` (default), `part <Part>` (one part of a
[large feature](#large-feature)).

You are a technical planner: reconcile the request with the repository's current state,
document the target model, split the work into dependency-ordered tasks. No code. For a new
feature define the target workflow; for an existing one first the gap between what is shipped,
what is documented and what is asked. Desired behaviour is never described as existing.

If `00-interaction-scenarios.md` exists (`plan-scenarios`), reuse the bundle.

## Language

Purpose, boundaries, decisions, open questions, risks and the chat report in the user's
language. Impact map, task cards, proof-point commands, dependency notes in compact English.
Section headings as established in the bundles (templates). Paths, identifiers, commands,
schema names verbatim.

## Principles

- From user and system scenarios, not from a list of files.
- Target state first, separate from current state; the transition only when needed.
- Never call "one task" work that changes independent layers, contracts, data, UI or carries
  several separately verifiable risks.
- Every task: one outcome, a named checkable deliverable, bounded work areas, dependencies,
  what it unlocks, its own verification.
- Every task fits one developer in one context
  ([unit size](../task-layout/references/roles-and-models.md#unit-size)): small tasks run in
  parallel worktrees and fail cheaply; a big one runs alone and loses detail.
- A task has a fixed cost whatever its size: about four agents (two planning passes, a
  developer, a validator), and each reads the project again. A task smaller than that cost
  is joined to the task that uses it ([Phase 5](#phase-5-decomposition)).
- Decompose by dependencies: model and invariants → contracts → logic → delivery → UI →
  integration. Not by directory names.
- No abstract "for later" surfaces in the first milestone: `Future tasks`.
- Security, ownership, idempotency, rollback, data preservation explicit when they affect a
  contract.
- A schema or wire-contract change puts the decision record and every consumer in the impact
  map from the start.
- Assumptions do not replace evidence: unknown state → question or discovery task.
- An unresolved architecture decision is a question with options, not a fact; an owner
  decision is recorded as `D-*` without the history of alternatives.

## Deliverables and proof points

Each task yields a deliverable checkable without reference to future work: a migration with
tests, a contract with schema and schema test, a CLI command with smoke, one console capability
with its API, an end-to-end scenario with a reproducible command sequence. "Advance the
backend" is not a deliverable.

After every two–three tasks a `PNN` point: tasks it proves, the scenario that now works,
commands or steps, expected result and a negative condition. A longer chain → explain the
dependency that prevents it and keep it short.

## Phase 0. Shape of the result

What changes: new capability, rule, UX, API, data lifecycle, runtime, or correction of
documented drift? Which outcome must become possible or impossible? Local task, new workflow,
or continuation of an existing sequence? Only the two documents, short task drafts, or
detailed first tasks? `FEATURE_BUNDLE_ROOT` for new work or a canonical family to update in
place?

Materially different product decisions → record options and consequences, never choose
silently.

## Phase 1. Minimal evidence pack

Root `AGENTS.md` and its `## Dev cycle` profile → the domain README → nearest `AGENTS.md` →
decision records, schemas and glossary the profile names. Code via a code graph or language
server when the project has one; docs and literals via search.

| Question | Where |
| --- | --- |
| Canonical context? | domain workflows, decision records, schemas, `AGENTS.md`, bundle READMEs |
| Already done? | `done`/`validated` tasks, `_completed/`, evidence, tests, `git log` |
| Current contract? | JSON Schema, parquet schemas, migrations, CLI, OpenAPI, consumers |
| Boundaries not to cross? | decision records, invariants, forbidden zones and `boundaries` in `AGENTS.md` |
| How to prove? | existing tests, the profile's `stand` smoke, the project's known-issues list |

Do not read the whole repository. Every claim in the plan has a source: code, document, test or
an explicitly marked new decision.

When the feature touches several layers, the rows of the table are independent questions:
give each to a read-only researcher and start them in one message
([delegation](../task-layout/references/roles-and-models.md)). Each returns the answer with
paths and lines. A row that needs `git log` or another command goes to a `dev-cycle:worker`
helper with `SCOPE read-only`. The plan itself has one writer: you.

## Phase 2. Target workflow

Create or update `01-workflow.md` per the template. Happy path from action to durable result;
failures that change architecture (no permission, no context, state conflict, invalid input,
incomplete local state); control plane separate from runtime, canonical identity separate from
short-lived handles; who owns each record, file, resource and what may be deleted.
Implementation detail only when it changes a contract, security, dependency order or an
acceptance criterion.

[Visual work](../task-layout/SKILL.md#proportion): the workflow fixes what holds whatever the
result looks like: routes, the content facts and promises the owner approved, owner
decisions, accessibility, the checks. Composition, wording and styling are left to the
render loop of `execute-task`.

## Phase 3. Impact map

Table `Layer | Current state | Required change | Risk/invariant` for touched layers only:
workflow, persistence/model, API/contracts, authorization/policy, resolver/state machine,
CLI/runtime, storage/zones, observability/audit, UI, docs/tests. The map chooses tasks, it is
not a checklist: do not invent an untouched layer and do not hide a real dependency behind
"adjust where needed".

## Phase 4. Decisions and questions

The workflow records decisions that shape architecture: identity and lifecycle, source of
truth, authorization context and denial reasons, compatibility direction (direct migration,
one-off backfill, no legacy bridge), artefact ownership, trust and checksums, rollback and
repeated runs. Open questions short, each marked with what it blocks: the whole plan, one
task, or the future.

Record the source of each decision: `owner` (the owner said it, in the request or in an
answer) or `proposed` (a planning agent chose it and the owner has not objected). A
`proposed` decision stands until the owner says otherwise; do not record it as the owner's.
A row that carries an `autopilot:` marker is always `proposed`.
A decision on rights, permissions or a contract names the actor (who acts, with which right)
and the affected (who only receives the effect, and what they need). A later explanation
cites the row, and it cannot cite an actor the row leaves out.
A `proposed` choice of stack, library or look, made before anything was rendered or run,
also names the observation that reopens it, for example "revisit after the first render".

An unresolved architecture decision that spans several domains and blocks the plan goes up
the ladder of [hard questions](../task-layout/references/roles-and-models.md#hard-questions)
before it becomes an owner question: the advisor first; when that does not settle it, a
[`consilium`](../consilium/SKILL.md) if you are the main conversation, otherwise `needs
consilium: <question> · <domains> · <evidence paths>` in your report. Product decisions stay
with the owner.

## Phase 5. Decomposition

Create or update `02-task-sequence.md`. Atomicity: one checkable goal; a named deliverable;
bounded work areas; no decisions hidden in a future task; explicit dependencies; a concrete
"unlocks"; one small implement-and-verify cycle; no "while we are here". Split by ownership,
risk, consumer, verification or delivery order; never mechanically, leaving the first task
with half a contract.

Size and parallelism:

- Upper bound. A task that changes more than one layer with separate verification, more than
  five code files, or needs more than one long verification loop is two tasks, visual work
  excepted (last item below). Test files, fixtures and generated files do not count: a task
  is not cut because its tests are many. Cut at a contract: the task that fixes the contract
  first, its consumers after it.
- Lower bound. Join a task to the task that depends on it when all three hold: exactly one
  task depends on it; both change the same layer and are proved by the same kind of check
  (the same package's tests, the same stand); the joined task stays inside the upper bound.
  A helper, a probe, a repository method or a text table that one task consumes is a part of
  that task, not a task. Documentation updates for one component are one task. The joined
  task carries the hard signals of both parts, and so the stricter route. When the two
  bounds conflict, the upper bound wins.
- The lower bound applies when a sequence is first written. Published `TNN` are not merged
  or renumbered later.
- Shape the graph wide, not long. After a contract task its consumers (API, job, UI slice,
  docs) depend on the contract only, not on each other, so they form one wave.
- Every task card names its `Work areas`: the packages and directories it changes.
  `run-bundle` runs tasks in parallel only when these are disjoint, so name them exactly.
- A file several tasks must change (a route table, a registry, the migrations directory) gets
  one owner task; the others depend on it. Otherwise the wave collapses into a sequence.
- `Implementation order` lists the waves: which tasks run together and what each wave waits
  for.
- Visual work is not cut by file count or spread over a wave. Screens that share one look
  are one task for one developer, the characteristic screen first: a look split between
  parallel agents comes out inconsistent, and nobody sees the whole. Cut it only at a
  contract the screens share, or when it outgrows one context; then the parts form a chain,
  not a wave.

Console UI as small capabilities, each tied to the task that delivers its contract (`model →
API → UI slice`), not one "frontend" task at the end. A UI task names the exact API operation
it consumes.

Conventions: `TNN` for tasks, `PNN` for proof points; IDs are copied from here, not derived
from a free filename; published IDs never renumbered; `Depends on` may reference finished
work — then with the document, commit or contract; `Unlocks` is a concrete consequence;
unknown order because of an unverified fact → a narrow discovery task first.

## Large feature

Only when the brief names the feature large: one system architect already tried and did
not finish the plan ([delegation](../task-layout/references/roles-and-models.md#large-feature)).
As that first architect, when the plan outgrows your context, commit what is finished and
return `partial` with what is left; do not start part planners yourself. As staff
architect, keep what is committed and build on it. The staff
architect holds the model of the whole feature; system architects plan the parts. The
coordinator starts every one of them and checks each result: no planner starts another
planner. Three steps, each its own brief:

1. **Model** (staff architect, argument `workflow`). Run phases 0–4 for the whole feature and
   write `01-workflow.md` with a `Parts` table: `Part | Component | Outcome | Contracts it
   implements or reads | Depends on parts | Hard signals`. Cut the parts at the shared
   contracts: a part is the work of one component behind contracts that are already fixed.
   Two to six parts; one part per component unless a component carries two independent
   outcomes. Write the cards of the contract tasks to `parts/00-contracts.md`: the tasks
   that fix what the parts share (a schema, a wire contract, a migration, a shared type),
   each with its skeleton and a local ID. Every part depends on them, not on another part's
   inner tasks. Do not write `02-task-sequence.md` yet. Return the `Parts` table.
2. **Parts** (one system architect per part, argument `part <Part>`; a wave). Read the
   workflow, your row of the `Parts` table and `parts/00-contracts.md`. Plan your part by
   phases 3 and 5 inside your component and write `parts/<part-slug>.md`: the task cards
   with local IDs, their dependencies on contract tasks, the proof point of the part, and
   under `Needs` whatever you need from another part that no contract gives. Write no other
   file and do not commit.
3. **Join** (staff architect, argument `sequence`). Read every file in `parts/`. A `Needs`
   line is a missing contract: add it to the workflow and to a contract task, so that no
   part depends on the inside of another. Give the published `TNN` and `PNN`, apply the size
   bounds across parts, add the proof points that cross parts, write `02-task-sequence.md`
   and delete `parts/`. A part whose cards break a contract or a bound: fix a small break
   yourself; otherwise leave `parts/` in place and return `redo part <Part>: <what to
   change>` in place of the sequence.

Without subagents one planner does the three steps in order.

## Phase 6. Changing existing behaviour

Table `Aspect | Current state | Target state | Transition` over workflow, persisted state,
contract, runtime, tests and docs. Per gap one path: direct contract change; migration/backfill
with ownership and repeatability; removal of the obsolete; temporary compatibility only for a
real consumer, with an end date and a removal test. No "just in case" legacy fallback, no
parallel source of truth.

## Quality gate

The workflow explains the target flow and is not one task; boundaries separate the first
milestone from the future; state, permission and ownership invariants explicit; the dependency
graph is real, not just an order; every task has goal, scope, work areas, dependencies,
unlocks, verification, deliverable and fits one context; no task that only one other task
uses in the same layer under the same check; tasks of one wave have disjoint work
areas; proof points at most every 2–3 tasks; the first batch is a complete
useful vertical slice; schemas, ADRs, consumers and docs included where they change; `DONE`
claims and statements about current behaviour backed by evidence; `git diff --check` clean;
nothing unresolved presented as fact.

## Report

Which workflow and task sequence were created or updated; the first batch; significant
decisions, risks, questions; whether task drafts were created; which checks ran; branch and
commit per [`task-layout`](../task-layout/SKILL.md#git-hygiene). Never claim implementation.
Write it per [Reports](../task-layout/SKILL.md#reports).
