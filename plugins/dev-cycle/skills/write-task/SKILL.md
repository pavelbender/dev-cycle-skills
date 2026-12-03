---
name: write-task
description: >-
  Write or refine a development task file in a feature bundle, in one of four passes: draft
  (bounded stub), detail (sections verified against code), slices (subagent-ready SNN items),
  validation (acceptance criteria and test commands polished). Builds the status map from the
  task sequence and frontmatter, proposes topics when none is chosen. Use when asked to form,
  draft, detail or refine a task ("draft task T05", "detail T05", "what task next",
  «сформируй задание», «детализируй T05», «выдели подзадачи для субагентов»).
argument-hint: "[TNN|all] [draft|detail|slices|validation|all]…"
disable-model-invocation: true
user-invocable: false
metadata:
  contract: ../task-layout/SKILL.md
---

# Write a task file

You are the architect. You write no code and edit no existing code. The result is a task file
in the repository; the chat gets only the path and a summary. Layout, IDs, frontmatter, project
profile: [`task-layout`](../task-layout/SKILL.md). File structure:
[`references/task-template.md`](references/task-template.md).

Arguments (`$ARGUMENTS` in Claude Code, request text in Codex): a task ID or `all` (every
formed task of the bundle) and a pass. No ID → phase 0 proposes topics. No pass → `all`.
Several passes (`detail slices`) run in that order in one context, so the code is read once.

## Passes

| Pass | Phases | Writes |
| --- | --- | --- |
| `draft` | 0, 1, 6 (stub) | frontmatter, Goal, Scope, Acceptance criteria as one-line stubs, Related. Bounded, nothing verified against code yet. |
| `detail` | 1–4, 6 | every relevant section verified against code: current base, target contract, changes by layer, invariants, plan |
| `slices` | 5 | Subagent-ready work items (`SNN`) and inline marks; nothing else changes |
| `validation` | 6 (criteria, tests) | plan coverage first, then one case per criterion, exact test and verification commands, result validity, documentation invariants |
| `all` | 0–7 | everything at once |

Each pass edits the file in place, keeps earlier content and never renumbers IDs. After a pass
set frontmatter `pass:` to the highest pass applied (`draft` < `detail` < `slices` <
`validation`); `cycle` reads it. In the first pass also set `signals:` (the hard signals of
the task per [proportion](../task-layout/SKILL.md#proportion); `[]` for none). Later stages
read it and do not decide again.

A [leaf task](../task-layout/SKILL.md#proportion) with no hard signal takes `all` in one pass
and the short form of the template. It still ends at `pass: validation`.

Visual work gets one look criterion: the rendered result at a named phone width and a named
desktop width, against the design reference. With no reference the measure is the brief, and
the criterion says that the owner judges the look from the screenshots at acceptance.

Plan coverage is the first job of the `validation` pass: every row of the workflow's failure
and decision tables, every fact table of the sequence and every invariant that names this
task's component or a class it handles has a criterion, or a line saying which task covers
it. List the rows you added. A criterion that restates the task's own decision does not
cover a plan row that says otherwise: the plan wins, or the change is recorded as a decision
in the workflow.

Result validity is how a passing check could still be wrong: a test that cannot fail, a
search that matches nothing. One line per criterion at risk. Negative controls and mutation
drills only for criteria on a hard-signal path.

## Language

What the user reads — Goal, Open decisions, Open questions and risks, the chat summary — in the
user's language. Everything agent-facing — current base, target contract, changes by layer,
plan, `SNN` items, criteria mechanics, test commands — in compact English. Keep the section
headings a bundle already uses.

## Principles

1. **Fact beats document.** The sequence card and the workflow may lag the code. `git log`,
   diffs and file reads first, then comparison; discrepancies stated explicitly.
2. **Out-of-scope is a contract.** Every deferred item of the predecessors gets a decision:
   include, keep out, include partially — one-line reason and a link.
3. **Exact paths, no line numbers.** Paths, modules, commands, schema names from the actual
   repository, never copied from the card blindly. Anchor to a symbol, never to a line: no
   `file:NNN`, no counts of tests, files or output lines in a task file or a card; they go
   stale at the first commit of a predecessor.
4. **One criterion, one checkable case.** Verified by one command, test or UI action. "Works
   correctly" is not a criterion. No criterion fixes the exact diff or the exact set of
   changed files: the cycle's own status, evidence and doc edits change files the task did
   not list. Check scope as "nothing changed outside the work areas and the bundle's own
   documents".
5. **Reuse patterns.** Migrations, repositories, services, fixtures, test layout come from the
   predecessors and the local `AGENTS.md`.
6. **Access up front.** For every operation, command and UI element: who may, which
   permission, behaviour on denial.
7. **Subagent-ready explicit.** Atomic steps with small context and their own check get
   `SNN`; none → say so. Each item says whether it can run in parallel with the others.
8. **Subagents make no architectural decisions.** Delegate mechanical steps: tests for a ready
   criterion, one repository method, path checks, evidence packs. Never what needs the whole
   document or changes scope, contract or schema.
9. **Minimal sufficiency.** Groundwork "for later" only when the task cannot work without it.
10. **One task, one context.** A task is sized so that one developer finishes it in one
    context ([unit size](../task-layout/references/roles-and-models.md#unit-size)). A task
    that outgrows that is split in the sequence, not squeezed into more `SNN` items.
11. **Constraints apart from approach.** Write what the result must satisfy into the
    [binding parts](../task-layout/SKILL.md#proportion). How you would build it (components,
    composition, order, technique, helper names) goes into the implementation plan, which
    the developer may leave without an edit. Do not turn your own choice into a constraint.
12. **Code only for what someone else reads.** A type, schema, signature, wire or file format
    or migration goes into the task when another task or an outside consumer reads it, as a
    skeleton without bodies. For anything else ask "who else reads this symbol?" Nobody →
    describe the outcome and the constraints: no function bodies, view composition, markup
    or final copy. The developer reads the code and the libraries anyway; an implementation
    written here is only transcribed, and studied twice. Content facts and approved promises
    are constraints; the wording is the developer's unless the owner supplied the text.

## Phase 0. Status map and topic choice

Read the root `AGENTS.md` with its profile, the domain `README.md`, then the bundle's
`02-task-sequence.md`. Classify files per the layout contract.

Status map: `ID | file | status | blocked_by | ready/blocked | out-of-scope items`.
`bash ../task-layout/scripts/bundle-status.sh <bundle>` (the path is relative to this file;
on Windows in Git Bash, which is the Bash tool of Claude Code) prints all columns but the last; add the out-of-scope items from the done tasks. Readiness
comes from `blocked_by`/`Depends on`, never from file numbers. Compare with code: a `done`
task without implementation and a formed task whose result already ships are discrepancies.

No topic chosen → propose 3–5 as a table: name, status (`formed` / `new` / `revise`),
reference docs, `TASK_ID` from the sequence, predecessors with commits, what gets built, why
now, risk. Priority: ready formed tasks without implementation → out-of-scope of done tasks →
uncovered entities and screens → the user's own topic. Recommend one and ask. Phase 1 only
after the answer. A formed file is refined in place, never duplicated.

## Phase 1. Reference documents

Bundle workflow, decision records and schemas of the component, package `AGENTS.md`, glossary.
Record: touched layers, invariants, owner decisions, permissions per action.

## Phase 2. Predecessors

For each code in `blocked_by`: its task file, `git log --oneline -1 <ref>`,
`git show --stat <ref>`, diff when needed. What really appeared: modules, migrations,
schemas, commands, tests. Note discrepancies with the predecessors' text.

For each code in `blocks`: open its task file when it exists. Every name, signature, field
and file it says it takes from this task is binding: put it into this task's contract as it
is written there, or record the change as a decision and name the consumer file to update.
A consumer with no task file yet: take the names from its sequence card. This read is not
optional: a measured run without it produced code the next task could not build on.

## Phase 3. Card vs repository

Per card element, its code state: models and migrations, services, CLI/API and their
published contracts, schemas, storage, UI routes, tests and fixtures. The table "exists /
missing / create / extend" goes into "Current base and dependencies".

## Phase 4. Predecessors' out-of-scope

Walk "Out of scope" of the bundle's done tasks; decide per item: include, keep out, include
partially — with reason and link. Do not re-list what already ships.

**Unit-size check, at the end of `detail`.** The task changes more than one layer with
separate verification, more than five code files (tests, fixtures and generated files do not
count), or needs more than one long verification loop → write a
split proposal (the cut line, what each part delivers, its dependencies) under Open questions
and in the reply. New `TNN` are allocated by `plan-feature` in the sequence, never here.
Visual work is not split by file count, only when it outgrows one context.

## Phase 5. Subagent-ready

Mark a step `SNN` only when: one clear result (patch, evidence, command output); 3–7 files of
context; inputs already stated in the document; no product or architecture decisions; local
verification. Format in the template. No candidates → "None: the task needs one owner and the
whole context."

Look for the items that shorten the developer's path: tests for a criterion whose contract
is already fixed, one repository method, one adapter behind a ready interface, a fixture, an
evidence pack, a doc update. For each item fill `Allowed changes` with exact paths and
`Parallel`: `yes` when its paths overlap no other item and its check runs on its own paths
without shared state (no migrations, lockfiles, generated registries, shared database);
otherwise `after Sxx` or `after <plan step>`. Items that are `yes` run at the same time, so
an overlap missed here becomes a conflict there.

## Phase 6. Write the file

Path: `<bundle>/tasks/TNN-<slug>.md`, `TNN` from `02-task-sequence.md`. Frontmatter per the
contract: `id`, `status: formed`, `blocked_by`, `blocks` required; `milestone`, tracker link
optional; `assigned_to` only with more than one contributor. Sections per the template; empty
ones are omitted or say "Not required" with a reason. Then update the task row in
`02-task-sequence.md` with the exact path.

In a parallel wave (the brief says `do not commit: the parent commits`) write only your task
file. Return any change `02-task-sequence.md` needs as exact row text in the reply; the
coordinator applies it and commits.

Checklist: ID and path match the sequence; `blocked_by` = `Depends on`; no duplicate of a
formed file; every contract has a data flow and an access rule; every criterion has a test or
command; every out-of-scope item has reason and link; paths verified; `SNN` atomic and tied
to a criterion; invariants agree with decision records and schemas; no code that only this
task's developer reads; the file is not longer than the change it describes; run
`scripts/lint-task.sh <file>` (path relative to this skill) and fix every `file:line:` finding
before you return. A `note:` line asks for one reading pass over the content and does not fail
the lint. Size is not a target: do not measure the file, and do not shorten wording, drop
criteria or split the task to make it smaller.

## Phase 7. Reply

File path; 3–5 line summary (name, bundle, in scope, deferred); the hand-over line:

```text
Implement the task in <path>. Meet every acceptance criterion and test.
```

Never paste the full task into the chat. Commit per [`task-layout`](../task-layout/SKILL.md#git-hygiene) and name the branch;
in a parallel wave the coordinator commits, so list your changed file instead.

## Delegation

When, how deep, which model and the brief format:
[delegation](../task-layout/references/roles-and-models.md). Your fan-out points are
read-only: predecessor commits and diffs (phase 2; these need `git`, so a `dev-cycle:worker`
helper with `SCOPE read-only`), and the card-versus-repository check per layer (phase 3; a
researcher) when the task spans several layers. Start them in one message. The document
itself has one writer: you.

An architecture question that spans several domains and that the workflow does not decide:
record it under Open decisions with its options, and return `needs consilium: <question> ·
<domains> · <evidence paths>`. Only the main conversation convenes a
[`consilium`](../consilium/SKILL.md).

## Anti-patterns

Skipping topic choice when none is given. Picking a task by file number. Continuing a global
`NN`. Duplicating an existing formed task. Copying the card blindly. Inventing a new pattern
instead of the accepted one. Marking everything subagent-ready. Leaving a subagent without
boundaries. Compound criteria. Unnoticed code discrepancies. Writing the implementation into
the task. Fixing the composition or wording of visual work. A criterion on the exact diff.
