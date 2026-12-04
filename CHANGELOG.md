# Changelog

All notable changes to this project are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses
[Semantic Versioning](https://semver.org/spec/v2.0.0.html). While the version is below 1.0, a
minor version may change behaviour; such changes are listed under **Changed** and
**Removed**, with the steps to take under **Upgrade notes**.

## [Unreleased]

## [0.9.0] - 2026-12-04

### Changed

- **Slices are one optional line, not a pass.** The `slices` pass, stage 6, the
  "Subagent-ready work items" table, the inline marks and `SNN` IDs are gone. The `detail`
  pass may add one `Parallel parts` line to the implementation plan, for two shapes only: a
  part made of new files that is written against the code as it is now (a test harness with
  its baseline cases, a fixture set), and parts in separate build units that share no file
  and do not import each other. A handful of edits is not a part, however mechanical. The
  developer decides at execution what goes to a helper and writes the brief; a helper runs
  one stop command on its own paths and no tests; the task is verified once, as a whole.
- **`pass: slices` and `SNN` rows in older task files stay valid**: they read as `detail`
  and as hints. `--until slices` and `write-task TNN slices` mean `detail`. The stage
  number 6 is not reused.
- Decided by a consilium on 2026-12-04 and checked on two tasks of a real project. In the
  measured run a developer handed out one of seven written slices (a parity harness on
  untouched code) and did the six mechanical ones itself.

## [0.8.0] - 2026-12-03

### Added

- **Execution on the everyday tier, by the gate.** A worker whose `TAG` says
  `stage=execute`, `validate` or `fix` is rejected on `opus` unless the owner set
  `DEV_CYCLE_STRONG_EXEC=on`. On the measured fragment these roles were 55% of the cost on
  the strong tier; on Sonnet the run cost $15.94 against $20.34 with no loss on the judge,
  the hidden test, the consumer check or the mutation drills.
- **Plan coverage before test validity.** The `validation` pass of `write-task` and
  `validate-task` first check that every row of the workflow's failure and decision tables
  and every invariant that names the task's component has a criterion. A question about
  whether data is kept or reported as gone is settled the careful way on autopilot and goes
  into the workflow.
- **`cycle --lean`.** The plan stays; a task gets one developer who writes the contract,
  implements, checks and drills, with no separate planning passes or validator. The owner's
  choice only.

- `write-task` and `execute-task` read the task files of the tasks in `blocks` and keep the
  names those files take from the task. On the measured fragment this read was the only
  quality difference between a run with the plugin and a plain session, and no skill
  required it. `docs/run-costs.md` has the fragment table and the consilium record.

- **Gates as a hook, not as text (`hooks/gate.py`, Claude Code).** In a from-scratch run the
  coordinator passed no `model` on 8 Agent calls of 8, left the `TAG` line out of 4 briefs of
  8 and wrote the workflow and the sequence itself through the shell, although the skills say
  otherwise. A `PreToolUse` hook now rejects an Agent call for `dev-cycle:worker` or
  `dev-cycle:consilium-member` without `model`, a worker brief without `TAG`, and a main
  session that creates `00`–`02` or `tasks/TNN-*.md`. Edits of existing files pass.
  `DEV_CYCLE_GATES=off` turns the gates off.

- **`docs/run-costs.md`: run cost by plugin version.** One table for a repeatable task on the
  stand (cost, agents, API calls, first-call context, wall time, the acceptance gate), a row
  per version, and the single-stage measurements of this release in one place.

- **Staff architect, as a second attempt only.** Every feature is planned by one system
  architect first. When it returns `partial`, or passes 500 thousand context tokens without
  a complete sequence, or the owner asks, a staff architect (`opus`, `high`) writes the
  `Parts` table and the contract tasks, the coordinator starts one system architect per
  part and checks each part file, and the staff architect joins them into one sequence. No
  planner starts another planner. Not used up front: on a bundle with three components
  behind one contract the staff route cost $9.10 and gave 20 tasks, one architect $2.79 and
  12 tasks.

- **The deep tier (`fable`) runs only on the owner's request.** With the gate on, the
  coordinator chose `fable` for the planning stage twice of two, $3.0–3.4 a run. The system
  architect is now `sonnet` or `opus` by route; the gate rejects `fable` unless the owner
  sets `DEV_CYCLE_DEEP=on`.

### Changed

- **`lint-task.sh`: the 20000-byte ceiling is gone.** In the measured run 24 of 37 task files
  were trimmed to 19.9-20.0 KB from 20-24 KB, with up to 30 size checks per agent. Now a file
  fails only above 40000 bytes. Above 30000 (20000 with `signals: []`) the lint prints a
  `note:` that asks for one content pass, names no size and does not fail. `write-task` says
  size is not a target, and a brief must not carry a size for the document. Probe on a
  23.4 KB task file from that run (Sonnet): 12 calls, 640k context tokens and a file cut to
  19993 bytes before; 4 calls, 171k and no cut after.

- **Writing roles run as `dev-cycle:worker`, not `general-purpose`.** The new agent type keeps
  editing, the shell, subagents, the web and every MCP, and drops the host's publishing,
  scheduling and question tools (`Artifact`, `Workflow`, `AskUserQuestion`, `ScheduleWakeup`,
  `ReportFindings`, `CronCreate`, `CronDelete`, `RemoteTrigger`). Their definitions were sent on
  every call of every agent: `Artifact` alone is 11.7 thousand tokens. Measured on the stand
  (task T05, project settings): first-call context 41.6-43.8k -> 28.8k tokens, contract 4 of 4
  in all four runs. It is one type for all writing roles, not a tool list per role.

- **`plan-feature`: a task has a lower bound.** A task that exactly one other task uses, in
  the same layer and under the same check, is joined to that task while the result stays
  inside the upper bound; the joined task carries the signals of both. The five-file sign
  counts code files only (`plan-feature`, `write-task`, unit size, `coding-rules` cs-011).
  Replay of the sequence stage on one real bundle (Opus, `high`, same brief): 20 tasks with
  0.7.3, 12 with the rule; one run each. Not measured: what the larger tasks cost to execute.
- **`bundle-status.sh` prints a `route` column** (`full` or `merged`, from `signals:`), and
  `cycle` copies it into the stage brief.

### Added

- **`task-layout/scripts/drill.py`: mutation drills in one call.** It takes a JSON list of
  edits with their test commands, applies each, runs the test, restores the file byte for
  byte (also on a timeout) and prints `caught` or `MISSED`. `validate-task` runs drills
  through it and no longer restores with `git checkout`. In the measured run 285 drills were
  apply, test and revert by hand, 2.6 calls each; the calls after the first were 5.9% of the
  subagent context. Probe with a seeded test gap (Sonnet): the gap was found before and
  after, in the same number of calls, so the saving is not shown on the probe.
- **`run-report.py`: `calls` and `first ctx` columns**, and a totals line with the share of
  subagent context that is the start context paid again on every call.
- **`run-report.py`: a `code reading` line** (Read tool, file reads through the shell, searches,
  code-graph calls).

### Fixed

- **`run-report.py` counted a runner name in a path, a pattern or a heredoc as a test run,** and
  did not count a file read through the shell (`sed -n`, `cat`, `head`, `Get-Content`) as a
  read. On six days of one project: test runs 2936 -> 2603, files read twice 480 -> 2773.

## [0.7.3] - 2026-11-26

### Changed

- **`dev-cycle:researcher` and `dev-cycle:consilium-member` inherit the session's tools.**
  The `tools: Read, Grep, Glob` allowlist is replaced by `disallowedTools` (editing, shell, scheduling, publishing,
  subagents; for the consilium member also the web), so the agents reach the project's
  code-graph MCP and its hooks. The researcher gains the web and can take the consilium's
  researcher seat. MCP tools that write are barred by the agent text only.

### Added

- **`task-layout/scripts/run-report.py`.** Reads Claude Code transcripts (main thread and
  subagents) and prints per agent: tokens, tool calls, test minutes, polling-loop minutes and
  files read twice; totals add identical test commands run more than once. `--since`, `--until`,
  `--bundle`, `--totals`. Replaces hand-collected run reports with numbers from the transcript.
- **`TAG` line in the brief** (`bundle=… task=Tnn stage=…`), set in the delegation brief and the
  `run-bundle` developer and QA briefs, so a subagent transcript joins to its bundle and task.

## [0.7.2] - 2026-11-24

### Added

- **Rules for explanations to the owner.** `task-layout` Reports gains three rules: read a
  decision record again and cite its ID and path before explaining it, back "unchanged" or
  "verified" with a `file:line` read in the turn or write "not checked", and correct a wrong
  statement as "I said X. It is Y. This changes Z" instead of calling it wording.
  `plan-feature` and `consilium` reports now link Reports. `examples/AGENTS.dev-cycle.md`
  carries the same rules plus an on-demand "check claims" step, because plain chat loads no
  skill.
- **Decision rows on rights name the actor and the affected.** `plan-feature` and its
  workflow template ask a `D-*` row on rights, permissions or a contract for "Actor: …
  Affected: …". On the chat stand, explanations named the actor of such a decision in 0/5
  replies without it and 5/5 with it.

### Upgrade notes

- Paste the new "Explaining to the owner" section of `examples/AGENTS.dev-cycle.md` into your
  project's `AGENTS.md` or `CLAUDE.md`.

## [0.7.1] - 2026-11-23

### Added

- **`bundle-status.sh` lists tasks with `signals` and the title**, and given a domain folder
  prints every open bundle under it, so a coordinator gets all task files, statuses and
  frontmatter in one call.

## [0.7.0] - 2026-11-23

Test runs, file renames and coordinator waiting stop eating the wall clock. Source: thirteen
run reports from one product, reviewed by a consilium. The reports
show repeated full suites (17 full API runs, 222 machine-minutes in one bundle), polling loops
(97 minutes in another), about 15 link conflicts from `_DONE`/`_VAL` renames in one bundle,
and a coordinator turn that ended with work open.

### Added

- **`signals:` in the task frontmatter.** The hard signals of a task, set once by `write-task`
  and read by every later stage. `[]` means none: short route, short task form, no mutation
  drills, everyday-tier developer and QA. A list keeps the full route, mutation drills on the
  criteria it touches and a strong-tier QA. A missing field means hard.
- **Four more hard signals:** a redirect or untrusted input; concurrency or locks; deleting
  files outside the database; secrets or a rollout step.
- **Findings outside the task are one line** in the report, not an investigation. Visual work
  keeps at most two renders per width.
- **Test runs rules** in the delegation reference. Focused tests inside a task; a full package
  or suite only when a criterion names it or the task changes shared code; one full gate by
  the coordinator on the merged head; every run that backs a claim recorded with the commit
  SHA and the runner's summary line; no repeat of a run that is green on the same code; a long
  run is one background command and one wait; one test runner on a shared database.
- **Worktree hygiene line** for worker briefs: no `git stash`, a scratch directory of its own,
  stop a process only by a PID it started, unfiltered output when investigating a failure,
  `Edit` on CRLF files.
- **Grep before you change asserted behaviour.** `execute-task` and `fix` find every test and
  document that asserts the old value, by every spelling, before editing.

### Changed

- **A task file is never renamed.** Status lives only in the frontmatter; `_DONE` and `_VAL`
  are no longer written. Older files keep their suffix and are still read as that status.
- **Autopilot keeps data.** Choosing an option whose effect is to delete stored data is on the
  never-on-autopilot list: take the option that keeps it and list the skip.
- **`execute-task` and `fix` run `test` on the touched paths**, not on the whole package.
  `validate-task` cites the developer's green run on the same code instead of repeating it and
  checks a sample of the developer's mutation table.
- **`run-bundle` coordinator** no longer reruns a task's tests when the evidence holds a green
  run on unchanged code, and runs the full suites once at the close.
- **Coordinator rules apply with or without autopilot**: a message without a tool call ends the
  turn; "waiting on its own background work" notices are not returns; a return is relayed as a
  verdict line, the counts and the decisions it needs.
- **Returns are at most about 20 lines**; matrix and command output go to `evidence/`.

### Upgrade notes

- Put the slow packages of the project in the profile (`boundaries` or beside `test`) with
  their timeout flag, for example `go test -timeout 45m ./internal/seed`. Give a web `test`
  command a `{path}` so a focused run is possible.
- Nothing in a bundle under way needs a rewrite. Tasks without `signals:` are treated as
  hard until `write-task` sets it.

## [0.6.0] - 2026-11-18

Task files stop carrying records and numbers that go stale. Measured on a repeatable task from
a fixed checkout (three runs per variant): about 23% less spend per task, task file a quarter
shorter, acceptance checks unchanged.

### Changed

- **Records leave the task file.** Execution records go to `evidence/TNN-<slug>-run.md`,
  the validation matrix, commands and drift list to `evidence/TNN-<slug>-validation.md`. The
  task file keeps `status`, the `**Status:**` line and a link.
- **No line numbers or counts in a task file.** `write-task` principle 3 anchors to a symbol,
  never to `file:NNN`, and forbids counts of tests, files or output lines.
- **The task template is shorter.** The "Tests and validation" section is gone: every
  acceptance criterion names its own command. The implementation plan is at most ten lines.

### Added

- **`write-task/scripts/lint-task.sh`.** Flags `file:line` references, test and PASS counts,
  record sections and a task file over 20000 bytes. The `write-task` checklist runs it.

### Upgrade notes

- Task files already written keep their sections; nothing is rewritten.
- A project that read "Tests and validation" from task files by name reads the criteria instead.

## [0.5.1] - 2026-11-16

### Fixed

- **Autopilot no longer records its own choices as the owner's.** A decision made on
  `--auto` has Source `proposed` and names the observation that reopens it. Found on a
  pilot run where a font and a placeholder decision were written down as `owner`.

## [0.5.0] - 2026-11-15

The process is sized to the work, and visual work gets its own route.

### Added

- **`probe-paths` skill.** One call is one iteration: walks a few not-yet-covered scenarios
  on a live stand as different roles across every surface (web UI, API, CLI, TUI, local
  daemon, MCP server), runs subagents on concurrent-use edge cases, and records dead ends,
  missing reverse actions, UI/API permission mismatches, races and states with no way out.
  State lives in files, so `/loop` can repeat it. Finds and records only. New profile key
  `probe_notes`.
- **Visual work.** A task that names a design reference, or whose criteria judge a look, is
  planned as constraints and checks only. The developer renders the result early, compares
  it with the reference and improves it without an approval stop; the final screenshots go
  to `evidence/`. Screens that share one look are one task for one developer.
- **Decision source** in the workflow: `owner` or `proposed`. A proposed choice of stack,
  library or look names the observation that reopens it.

### Changed

- **The route is sized to the work.** `cycle` no longer runs every stage for every bundle.
  A hard signal (schema or migration, authorization, wire contract, stored data, more than
  one consumer) keeps the full route. Without one the planning passes run together:
  `plan-feature all`, then `write-task TNN all`.
- **A task file fixes constraints, not the implementation.** Code goes into a task only when
  another task or an outside consumer reads it, as a skeleton. The implementation plan is a
  suggestion: building it another way is not drift and needs no doc edit. A leaf task gets a
  short file.
- **No criterion on the exact diff or file set.** Scope is checked as "nothing changed
  outside the work areas".
- **Result validity is defined and bounded.** Negative controls and mutation drills only for
  criteria on a hard-signal path.
- **One commit per change of meaning.** Corrections a stage makes to neighbouring documents
  go into that stage's commit.

### Upgrade notes

- Bundles already under way keep the route their files show; nothing is re-planned.
- To get the previous behaviour for one bundle, ask `cycle` for the full plan.

## [0.4.0] - 2026-11-12

The plugin is tuned for Claude Fable 5.2, Opus 5.5, Sonnet 5.5 and Haiku 5.5, and reduced to
four commands.

### Added

- **`fix` skill.** Takes a bug report in any form (a sentence, a screenshot, a log, a
  failing test), reproduces the defect and finds the root cause, then chooses the path from
  the cause: a direct fix with a regression test, a briefed developer in a worktree with an
  independent check, or a planned change through `cycle`. The path moves up when the fix
  grows and down when the cause proves small. `--diagnose` reports the cause without a fix.

- **`consilium` skill.** Four or five read-only role agents study one hard cross-domain
  question independently, challenge each other in one round, and the chair records the
  decision with the dissent.
- **`automation` skill.** Sets up, retimes, pauses or removes all four scheduled agents in one
  pass: profile check, timing plan, dry runs, install in the order in which the collectors
  feed the workers. Every action also takes one agent, and `run <job>` starts one run now,
  outside the schedule.
- **Schedule intervals.** `--every` (`-Every` on Windows) for the scheduled agents: `30m`,
  `60m`, `2h` and other intervals that divide an hour or a day. A reinstall without the
  option keeps the interval and the start time.
- **Model and effort per scheduled agent.** Collectors run on `sonnet` at `high`,
  `autodebug` on `opus` at `high`, `autobacklog` on `opus` at `medium`; `--model` and
  `--effort` override them at install.
- **Delegation reference.** One document for when to delegate and what it costs, subagent
  layers, unit size, parallel work, the brief format, roles, and how each current Claude
  model behaves.
- **`cycle --plan` and `cycle --task <TNN,…>`**, and single-stage requests in plain words
  ("validate T07", "tidy docs/tasks/billing").
- **Read-only agent types** for Claude Code: `dev-cycle:researcher` and
  `dev-cycle:consilium-member`, limited to reading and searching.
- **`bundle-status.sh`.** Prints the status map of a bundle, the dependency waves of its
  unfinished tasks and the current stage, from the sequence and the task frontmatter.
- **Planning in waves.** Task files with no dependency between them are written in parallel;
  the detail and slices passes of a task share one agent.
- **`Work areas` per task** in the task sequence, and a `Parallel` column for subagent-ready
  items in a task file.
- **Reports section** in the layout contract: a report is written for a reader who has not
  seen the work.
- **Tests** for the scheduled-agent runner (bash and PowerShell) and for the status script.
- **`docs/anthropic/README.md`**: which statement of Anthropic's prompting guides each part
  of the plugin applies.

### Changed

- **`run-bundle` runs ready tasks in parallel by default** when their work areas are
  disjoint, at most five at a time. `sequential` restores one task at a time.
- **The QA developer starts at `high` effort**; every subagent call now names its model and
  effort explicitly.
- **A developer under `run-bundle` sets `done` and the `_DONE` suffix**; acceptance is the
  independent validation that follows.
- **`--no-stop` also skips the merge gate inside `run-bundle`.** A caller's ban on a step
  still holds.
- **Slice helpers may write in parallel in one tree** when their files are disjoint; the
  parent commits.
- **`coding-rules` is worded as plain imperatives.** The rule IDs `cs-001`…`cs-028` and
  their meaning are unchanged.
- **A dry run keeps the state directory out of `git status`**, so it can be made before
  install.
- **Project job notes can no longer relax a hard rule** of the unattended runs, except where
  the rule says so itself.
- **`process-diagram-convention.md`** is rewritten in neutral terms and linked directly from
  `plan-feature`.

### Removed

- **The stage skills as commands.** `plan-scenarios`, `plan-feature`, `write-task`,
  `execute-task`, `validate-task`, `run-bundle`, `tidy-folder` and `task-layout` are no
  longer listed or invoked directly; `cycle` reads them. `coding-rules` still loads on its
  own when the agent writes code.
- **The skills `autodebug`, `autobacklog`, `collect-issues` and `collect-backlog`.** The
  jobs themselves stay: their texts moved to `agent-jobs/jobs/`, and `automation` manages
  them.

### Upgrade notes

- Replace `/dev-cycle:<stage>` calls with `/dev-cycle:cycle` and a request in plain words,
  `--plan` or `--task`.
- Replace `/dev-cycle:<job> install` with `/dev-cycle:automation install --jobs <job>`.
- The first run of each installed scheduled agent after the update fails once and writes no
  ledger row: the installed runner updates itself during that run and works from the next
  one.
- Scheduled agents installed with an earlier version keep `opus` at `medium`, because their
  scheduler entry names the model. Reinstall them through `automation` to get the per-agent
  models.

## [0.3.0] - 2026-11-04

### Added

- **`cycle --auto`.** An autopilot that asks nothing: it takes the recommended option at
  every gate, records each decision where its question was, and never pushes, deploys or
  touches production.
- **Coordinator roles** (system architect, solution architect, UI/UX expert, developer, QA
  developer, researcher, release manager) with a model tier per role, for Claude Code and
  Codex.
- **Model notes.** A per-project record of which model and effort worked for which role and
  task kind; observed results override the starting values.
- **Git hygiene rule** for every skill that writes files: logical commits, only the files
  the skill changed, no turn ended with uncommitted work.

## [0.2.0] - 2026-11-02

### Added

- **Unattended scheduled agents**: `autodebug`, `autobacklog`, `collect-issues` and
  `collect-backlog`, each working on one item per run in its own worktree and branch, with a
  report and a ledger.
- **Runners** for Windows Task Scheduler (`agent-job.ps1`) and for cron on Linux and macOS
  (`agent-job.sh`).

### Fixed

- Job state ledgers that were committed by mistake are no longer tracked.

## [0.1.0] - 2026-10-29

### Added

- The first release: the skills `cycle`, `plan-scenarios`, `plan-feature`, `write-task`,
  `execute-task`, `validate-task`, `run-bundle`, `tidy-folder`, and the contracts
  `task-layout` and `coding-rules`.
- Plugin packaging and marketplace catalogs for Claude Code and Codex.
