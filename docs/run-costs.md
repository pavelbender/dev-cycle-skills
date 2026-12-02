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
