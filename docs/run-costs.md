# Run cost by plugin version

One table per repeatable task. A row is one plugin version, or no plugin; a cell is the mean
of the runs, with the range in brackets when there are several. Add a row when a version is
released; do not edit old rows.

## How a row is measured

The stand is outside this repository, in `D:\Projects\onion-stand\`.

- **Task.** T05 of the bundle `seed-screen-autoseed`: one Go adapter in the daemon with its
  tests. The plan is committed in the stand's base clone; there are no task files, no later
  history and no remote. A run plans the task, implements it and validates it.
- **Run.** `harness/run.sh <variant> <plugin_dir> <n> [model] [effort] [deadline] [budget]
  [setting_sources]`: a fresh clone, headless Claude Code with only that plugin directory,
  project settings only, coordinator on Sonnet at `medium`. The prompt is
  `cycle docs/tasks/cli-basics/seed-screen-autoseed --task T05 --auto`.
- **Quality gate.** `harness/gate.sh` runs an acceptance test written from the sequence card
  (four cases), the build and `go vet` on the result tree.
- **Numbers.** Cost in dollars as the host reports it, agents and API calls from the
  transcripts, the first-call context of a subagent in thousand tokens, wall time.

Limits. The task is small and has no hard signal, so it does not show the cost of a hard
task, of a bundle, or of the coordinator over a long run. Two or three runs a row: the
coordinator chose between 3 and 7 agents for the same input, so a difference under about a
third is noise. Project settings only: the owner's own hooks and MCP servers add about 12
thousand tokens to every first call and are not in these numbers.

## Task T05, full cycle

| Version | Runs | Cost, $ | Agents | API calls | First context, k | Wall, min | Contract 4 of 4 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| no plugin | 2 | 0.21 (0.19–0.23) | 1.0 | 9 | — | 1.0 | 2 of 2 |
| 0.5.1 | 3 | 3.39 (2.89–3.73) | 5.0 | 80 | 40.5 | 16.6 | 2 of 3 |
| 0.7.3 | 2 | 1.98 (0.80–3.15) | 4.0 | 52 | 42.7 | 14.7 | 2 of 2 |
| 0.7.3 + `dev-cycle:worker` | 2 | 0.80 (0.73–0.87) | 3.5 | 33 | 28.9 | 3.2 | 2 of 2 |
| unreleased `6d58a89` (worker, gates) | 2 | 2.10 (1.97–2.23) | 3.0 | 41 | 32.5 | 10.7 | 2 of 2 |

What the rows show:

- **No plugin** is one Sonnet session that reads the card, writes the code and its tests and
  commits: no task file, no documentation, no independent validation. It passes the same
  acceptance test. On a task this small the cycle costs 4 to 16 times a direct request, and
  this gate cannot show what the extra work buys.
- **The gate made the run dearer than 0.7.3 with the worker type.** Without the gate the
  coordinator passed no `model`, and every role ran on the session's Sonnet. With the gate
  it has to choose, and it chose `opus` for the architect and for the agent that ran the
  task, as the roles table says for a solution architect. The context per agent did not
  grow; the price per token did.
- The route still varies: one run gave planning and code to a single agent with no
  validator, the other used an architect, a developer and a validator.

## Single stages, other tasks

These are not comparable with the table above: other tasks, one run each. They are here so
that the numbers are in one place.

| What | Before | After | Model |
| --- | ---: | ---: | --- |
| Planning passes of one hard-signal task, context tokens | 9.0M (0.7.3, measured run of 37 tasks) | about 7.0M | Opus |
| of which the architect's passes | 4.6M | 2.2–3.3M | Opus |
| of which the QA validation pass | 4.4M | 4.3M | Opus |
| Task sequence of a three-component bundle, one architect | 20 tasks, $3.21 (0.7.3) | 12–13 tasks, $2.79–2.87 | Opus |
| The same, staff architect and four part planners up front | — | 20 tasks, $9.10 | Opus |
| Plan stage of a new feature, coordinator writes it itself (no gate) | $0.59 | — | Sonnet |
| The same, planned by a subagent on the deep tier | — | $3.00–3.42 | Fable |

## Fragment of a hard bundle: two tasks with hard signals

The stand is in `D:\Projects\onion-stand\dasr\`.

- **Base.** The bundle `device-asset-status-report` at the point where 14 of its 37 tasks
  are merged, as one commit with no history. T16 (removal check; `stored-data`,
  `consumers`) and T22 (reporter loop; `concurrency`, `secrets`, `consumers`) are reset to
  their drafts. A run details both tasks, runs their validation passes, implements and
  validates them.
- **Run.** `harness/run.sh <name> <plugin_dir|none>`: session on Opus at `high`, project
  settings only. With no plugin the prompt is "implement T16 and T22 of the bundle".
- **Quality.** `harness/score.sh`: build, `go vet`, the run's own tests; a hidden end-to-end
  test of T16 (10 cases; the reference passes 10, the base 0); the reference change of the
  consumer task T37 applied on the result, then build and its tests. `harness/judge.sh`: a
  blind judge on Opus ports the reference tests to the result's API and gives a verdict per
  reference criterion (23 for T16, 17 for T22). Calibration: on the reference with renamed
  API and two seeded defects it failed exactly those two criteria.
- **Decision rule**, written before the results (`PREREG.txt`): with one run a variant, a
  difference counts from 2 hidden cases, 3 judge criteria, or a build or consumer check that
  one variant passes and the other does not.

| Version | Cost, $ | Agents | API calls | Wall, min | Hidden T16 | Judge T16 | Judge T22 | Consumer T37 | Code / test lines |
| --- | ---: | ---: | ---: | ---: | --- | --- | --- | --- | --- |
| no plugin | 5.86 | 1 | 67 | 14.5 | 10 of 10 | 17 of 23 | 13 of 17 | does not build | 717 / 1075 |
| no plugin, plus one line: read the task files of the tasks in `blocks:` and keep their names | 7.32 | 1 | — | 21 | 10 of 10 | 17 of 23 | 12 of 17 | builds, tests pass | 766 / 1077 |
| unreleased `ed07906` | 20.34 | 10 | 311 | 24 | 10 of 10 | 17 of 23 | 13 of 17 | builds, tests pass | 632 / 1989 |
| the same, developer and code validator on Sonnet by the gate, plan coverage in the QA passes | 15.94 | 10 | 313 | 40 | 10 of 10 | 18 of 23 | 11 of 17 | builds, tests pass | 694 / 2248 |

One run a row. The plugin run was cut by the host after 21 minutes (a headless session
stops background agents 10 minutes after the coordinator's turn ends) and resumed in the
same session; the wall time excludes the idle 10 minutes. The judge cost $2.42–3.32 a
result and is not in the cost column. Judge T16 counts a `removed` row with a reason code
other than `absent` as a pass for both rows: the workflow does not fix that code.

What the rows show:

- **Cost 3.5 times, one quality difference.** The plugin run kept the names the consumer
  task file gives (`ReporterConfig` fields, `DeviceAccessToken`), so the reference T37
  change builds on it. The run without the plugin named the fields its own way.
- **The judge shows no difference.** Both results fail the same ten criteria (T16: 7, 9,
  10, 15, 16, 22; T22: 8, 10, 12, 17). These are rules the reference run decided in its own
  planning passes (which code a kept plugin reports, that a token failure of `invalid_grant`
  writes no device file, that a nudge after an `ok` pass sends a contact). The plan at the
  base does not hold them, and the planning passes of this run decided otherwise or did not
  raise them.
- **Where the $20 went:** developers 7.3, validation of the code 3.8, architect passes 3.8,
  QA validation passes 2.7, coordinator 2.3. All roles but one fix ran on Opus.
- The plugin run also left task files of 31 KB each, four evidence files and 710 changed
  documentation lines; the run without the plugin left 110. This gate does not value them.
- **The control row.** One sentence in the request reproduced the plugin's one gain: the
  session read the consumer task file and kept its names. On the failure rows of T22
  criterion 17 it passes 10 of 15 cases, as the plugin run does; the first run without the
  plugin passed 6. Its extra T22 failure (7) is a log word the judge mapped for the plugin
  run and did not map here.

- **Mutation drills on each result's own tests** (`harness/mut.sh`, 14 wrong behaviours put
  into the code one at a time, $1.0–1.6 a tree): no plugin 13 of 14 caught, no plugin with
  the line 13 of 14, plugin 12 of 14. The misses differ (cancel during a pass; an unreadable
  record; a `removed` row checked again and the spacing after recovery). No difference shown.

- **Developer and validator on Sonnet.** Execution fell from $7.32 to $2.68 and code
  validation from $3.81 to $2.56; the planning passes rose from $6.53 to $8.37. T22 lost two
  judge criteria on the separator of a log word only (`failed: x` for `failed x`); T16 gained
  one. Mutation drills: 14 of 14 caught, against 12 of 14. No difference in quality shown,
  cost down by a fifth.

### Consilium: what the cycle for a hard task should become (2026-12-03)

- Decision: a thin cycle for executing a task. The plugin keeps the bundle plan, the
  contracts between tasks, a short task file with a binding contract section and the rule
  to read the task files of the tasks in `blocks:`; one session implements and checks the
  task. Failure and decision tables are written once in the workflow at the plan stage.
  Reached by: majority, after the disputed fact was settled by the control run.
- Why: the one measured gain came from reading a consumer file, which no skill requires;
  the control run got it for one sentence. The per-task passes and the code validator
  ($10.3 of $20.3) moved no measure that counts under the rule written before the results.
- Members: system architect, opus, high: thin plugin, tables in the workflow; solution
  architect, opus, high: thin route, control run first; developer, opus, high: thin plugin,
  keep the contract section; QA developer (measurement validity), opus, high: measure
  first, then the thin plugin; QA developer, opus, high: keep a QA planning pass aimed at
  the plan's tables, cut the validator.
- Dissent: QA developer, a retargeted QA pass per task. Not adopted per task; its content
  goes into the plan stage.
- Conditions and follow-ups: the read-the-consumers rule in `write-task` and
  `execute-task`; a thin route measured on this fragment; a drill step stays inside the one
  session; whether the thin route is the default for hard-signal tasks is the owner's
  decision.
- Reopen when: a measurement on a long bundle shows drift or defects that the per-task
  passes or the validator prevent, or repeated runs show a judge gap of 3 or more criteria.
