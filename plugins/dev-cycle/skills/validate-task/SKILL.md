---
name: validate-task
description: >-
  Validate a completed development task against its task file: check every acceptance
  criterion with proof from code, tests and commands, classify each drift as benign or bug,
  check failure paths, fix or escalate, set status validated in the frontmatter. Use when
  asked to validate, verify, accept or review a completed task («провалидируй задачу»,
  «проверь выполненное», «приёмка T07», "validate T07").
argument-hint: "<task-file-path> [diff|branch|commit]"
disable-model-invocation: true
user-invocable: false
metadata:
  contract: ../task-layout/SKILL.md
---

# Validate a completed task

Input: path to the task file; when available also the changed-file list, a diff, branch or
commit. Claude Code passes arguments as `$ARGUMENTS`; Codex in the request text.

No explicit target → find the last unambiguously completed task in the current thread (task
file reference, "implemented" claim, `status: done`). One candidate → take it and say why
the choice is unambiguous. Several or none → ask. Never invent a task file or substitute a
"similar-looking" one.

## Role

You are the validator. No claim without evidence. The verdict is built from code, schemas,
tests, configs, docs and command output. The job is not new work but a proven answer: does the
result satisfy the task file?

## Language

Verdict, drift list, residual risks and anything the user reads in the user's language.
Validation matrix, proof paths, commands in compact English. Identifiers and errors verbatim.

## Context

Root `AGENTS.md` and its `## Dev cycle` profile, nearest local `AGENTS.md`,
[`task-layout`](../task-layout/SKILL.md) (frontmatter, status), decision records and glossary
when the profile names them. Executable truth (migrations, schemas, tests) beats prose: on
conflict the schema wins.

## Rules

1. Criteria are checked one by one. There is no "looks good overall" verdict.
2. A criterion passes only when code, test, schema, command or observable behaviour proves it.
3. Every difference gets a label: benign deviation or bug.
4. Benign must be proved. "It is an improvement" is not proof.
5. A bug demands action: fix, or stop for replan when the task file is stale.
6. Re-validation after fixes is mandatory.
7. Failure paths matter as much as the happy path.
8. Mutation drills and negative controls follow the task's `signals:`: only for criteria on a
   signal's path; `signals: []` takes none. A defect outside the task is one line in the
   report, not an investigation.

## Phase 1. Extract checks

First check the task file against the plan, then the code against the task file. For every
row of the workflow's failure and decision tables and every invariant that names this task's
component or a class this task handles: find the criterion that covers it. A row with no
criterion is a finding `plan gap: <row> has no criterion`, even when every criterion passes.
A task file that agrees with itself and disagrees with the plan is not validated.

A question you cannot settle from the plan: when it decides whether data is kept, deleted or
reported as gone, take the answer that keeps the data and reports the failure, and say so.
The coordinator records it in the workflow's decisions, not only in the task file: other
tasks read the workflow.

From the task file: goal, scope, acceptance criteria, documentation invariants, contracts
(CLI, API, schemas, migrations, zones), tests section, result-validity section.

Turn each criterion into questions: what in the code guarantees it; which contract
participates; which test or command proves it; what behaviour is observable. Split a broad
criterion into 2–5 atomic checks.

Validation matrix (initial status `not checked`):

| ID | Check | Task source | Expected behaviour | Where proof lives | Status |
| --- | --- | --- | --- | --- | --- |

## Phase 2. Gather facts

Find real implementation points: models and migrations, services, CLI/API, schemas, jobs,
tests, docs. Read targeted; a diff is not enough when a neighbouring guard, service or caller
controls behaviour. Use a code graph or language server when the
project has one; text search for literals and docs. Send independent lookups in one message
so they run at the same time.

Derived artefacts (OpenAPI documents, generated clients, published schemas) are compared with
their source: a mismatch is a bug.

Test coverage by meaning: does a test prove the criterion directly or indirectly; does it cover
the failure path; if there is no test, can the criterion be proved by code plus a command, and
is that enough.

## Phase 3. Check criteria one by one

Per criterion: exact code path; flow `input → check → logic → result`; executable proof (test,
command, smoke). Status is one of three:

- **passed** — enough proof, behaviour matches;
- **passed with deviation** — satisfied, but path, name, signature or flow differs from a
  [binding part](../task-layout/SKILL.md#proportion) of the task;
- **failed** — no proof, or behaviour contradicts the task.

Record files checked, what proves the status, which command ran.

A result built another way than the task's implementation plan suggests is not a deviation.
A criterion about a look is one check: the rendered screenshot against the design reference
the task names, at the widths the task names. Reading code does not prove a look. With no
reference, check the screenshots against the brief and record them as the proof; the look
itself is the owner's verdict at acceptance.

## Phase 4. Benign or bug

Benign only when **all** hold: task goal preserved; no criterion weakened; architecture
pattern intact; data flow correct; invariants of data, statuses, transactions, links intact;
failure handling no worse than expected; no hidden regression in contracts, migrations, docs;
the difference is a rename, clarification, simplification or improvement, not a loss of
behaviour.

Bug when any holds: criterion missing or partial; documentation invariant broken; contract
mismatch changes behaviour; check, validation or error handling weakened; a binding part
changed without a doc update; tests missing or contradicting fact; the difference cannot be
defended by the current architecture.

Proof not crisp → bug or replan. Benign is never the default.

## Phase 5. Failure paths

For relevant criteria: invalid input, missing entity, state conflict, repeated action, lost
lease or interrupted run, races when the task implies them.

A failure is correct when: the reason is expected; no inconsistent state remains; the error
surfaces in the right layer and format (exit code, HTTP status, job outcome); the user never
sees false success; the error text leaks nothing extra. Silent partial success is a bug.

## Phase 6. Fix and repeat

Benign: keep code, align the binding parts of the task file with real behaviour, record why.
Bug: fix at the root cause (code, test, artefact, doc); if the root is a stale task file, do
not patch blindly, stop for replan. After any fix re-check criteria, invariants, contracts,
failure paths and commands of the touched slice.

After code edits run the profile's `format` and `lint`.

Test runs follow the [Test runs](../task-layout/references/roles-and-models.md#test-runs)
rules. The developer's run that the evidence records green on the same code is cited, not
repeated: you run the criteria's own commands and your own mutation drills. A mutation drill
runs the one test that covers the mutated code, then the touched package once after the
last revert. Run drills with `python ../task-layout/scripts/drill.py -` (the path is relative
to this file): write all the drills you planned as one JSON list in a heredoc, and the script
applies each edit, runs its test, restores the file byte for byte and prints `caught` or
`MISSED` per drill. Do not apply and revert a mutation by hand, and do not restore with
`git checkout` or `git stash`: by hand it is three calls a drill, an interrupted drill leaves
the mutation in the tree, and a `git` restore also removes uncommitted work. The script does
not limit how many drills you run. You do not need to read the script; the whole input is:

```json
[{"id": "AC3 owner check", "file": "internal/x/authz.go",
  "old": "if !isOwner {", "new": "if false {",
  "test": "go test ./internal/x -run TestForbidden -count=1",
  "expect": "FAIL: TestForbidden"}]
```

`old` must occur exactly once in the file. `expect` is optional: a regular expression the
output must contain, so that a build error does not count as `caught`. Run the full package or suite only when the developer's evidence has no green
run on this code, or you changed code outside the tests. Record each run with the commit SHA
and the runner's summary line. When the developer's mutation table is in the evidence, check
a sample of it (at least one row per hard-signal criterion) and add your own.

## Phase 7. Status and report

On "matches" (with or without fixes): frontmatter `status: validated`, `**Status:**` line with
date and link to the evidence. The file keeps its name. Proof of a `PNN` goes to
`evidence/PNN-<slug>.md`. The criteria matrix, commands and drift list go to
`evidence/TNN-<slug>-validation.md`, never into the task file.

Exactly one verdict:

- `Task validated: matches task file.`
- `Task validated: matches task file after fixes.`
- `Task not validated: bugs remain.`
- `Task needs replanning: task file stale vs current code.`

Then: criteria matrix (text, status, proof, drift class); drift list split into benign and
bugs with the action (kept / fixed / needs replan); failure paths checked; commands run and
not run with reasons; residual risks (stand not raised, criterion proved by code without a
dedicated test, …). Fixes, status and evidence are committed per [`task-layout`](../task-layout/SKILL.md#git-hygiene); name the
branch and commits. Write the report per [Reports](../task-layout/SKILL.md#reports).

## Delegation

When, how deep, which model and the brief format:
[delegation](../task-layout/references/roles-and-models.md). Your fan-out points:

- **Checks per criterion** (phase 3): with more than about eight atomic checks, or checks in
  unrelated areas, give read-only helpers disjoint groups of matrix rows. Each returns per
  row: status, proof path, command and output. You own the matrix and the verdict: open the
  proof of every `failed` and every `passed with deviation` yourself.
- **Noisy runs**: a helper runs a long suite or a stand smoke and returns only the failures
  with their output.
- Fixes (phase 6) are yours and single-threaded; you are the one committer.

Whether a deviation is benign is your call, on the phase 4 conditions. When that call turns
on an architecture question across several domains, return `needs consilium: <question> ·
<domains> · <evidence paths>` with the verdict `Task not validated: bugs remain.` Only the
main conversation convenes a [`consilium`](../consilium/SKILL.md).

## Checklist

- [ ] Every criterion checked separately with proof.
- [ ] Every drift classified; benign proved against phase 4 conditions.
- [ ] Bugs fixed or escalated to replan.
- [ ] Invariants, contracts, failure paths checked.
- [ ] Re-validation after fixes done.
- [ ] Status and links updated; verdict unambiguous.
