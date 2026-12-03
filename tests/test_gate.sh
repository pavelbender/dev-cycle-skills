#!/usr/bin/env bash
# Check hooks/gate.py: which tool calls it rejects. usage: tests/test_gate.sh
set -uo pipefail
gate=$(cd "$(dirname "$0")/../plugins/dev-cycle/hooks" && pwd)/gate.py
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
cd "$tmp"; mkdir -p b/tasks; echo x >b/02-task-sequence.md
fail=0
# check <name> <want exit> <hook json>
check() {
  python "$gate" <<<"$3" 2>err; rc=$?
  if [ "$rc" = "$2" ]; then echo "ok   $1"; else echo "FAIL $1: exit $rc"; sed 's/^/     /' err; fail=1; fi
}
tag='TAG      bundle=b task=T01 stage=execute\nROLE     developer; sonnet, medium'
check 'worker with model and TAG'      0 "{\"tool_name\":\"Agent\",\"tool_input\":{\"subagent_type\":\"dev-cycle:worker\",\"model\":\"sonnet\",\"prompt\":\"$tag\"}}"
check 'worker without model'           2 "{\"tool_name\":\"Agent\",\"tool_input\":{\"subagent_type\":\"dev-cycle:worker\",\"prompt\":\"$tag\"}}"
check 'worker without TAG'             2 "{\"tool_name\":\"Agent\",\"tool_input\":{\"subagent_type\":\"dev-cycle:worker\",\"model\":\"opus\",\"prompt\":\"ROLE developer\"}}"
check 'consilium member without model' 2 '{"tool_name":"Agent","tool_input":{"subagent_type":"dev-cycle:consilium-member","prompt":"x"}}'
check 'consilium member needs no TAG'  0 '{"tool_name":"Agent","tool_input":{"subagent_type":"dev-cycle:consilium-member","model":"opus","prompt":"x"}}'
check 'fable without the owner switch' 2 "{\"tool_name\":\"Agent\",\"tool_input\":{\"subagent_type\":\"dev-cycle:worker\",\"model\":\"fable\",\"prompt\":\"$tag\"}}"
DEV_CYCLE_DEEP=on check 'fable with the owner switch' 0 "{\"tool_name\":\"Agent\",\"tool_input\":{\"subagent_type\":\"dev-cycle:worker\",\"model\":\"fable\",\"prompt\":\"$tag\"}}"
check 'opus for execute'              2 "{\"tool_name\":\"Agent\",\"tool_input\":{\"subagent_type\":\"dev-cycle:worker\",\"model\":\"opus\",\"prompt\":\"$tag\"}}"
DEV_CYCLE_STRONG_EXEC=on check 'opus for execute, owner switch' 0 "{\"tool_name\":\"Agent\",\"tool_input\":{\"subagent_type\":\"dev-cycle:worker\",\"model\":\"opus\",\"prompt\":\"$tag\"}}"
check 'opus for plan'                 0 "{\"tool_name\":\"Agent\",\"tool_input\":{\"subagent_type\":\"dev-cycle:worker\",\"model\":\"opus\",\"prompt\":\"TAG      bundle=b task=T01 stage=plan\"}}"
check 'other agent types pass'         0 '{"tool_name":"Agent","tool_input":{"subagent_type":"Explore","prompt":"x"}}'
check 'main session creates workflow'  2 '{"tool_name":"Write","cwd":".","tool_input":{"file_path":"b/01-workflow.md"}}'
check 'main session creates task file' 2 '{"tool_name":"Write","cwd":".","tool_input":{"file_path":"b/tasks/T01-x.md"}}'
check 'main session via shell'         2 '{"tool_name":"Bash","cwd":".","tool_input":{"command":"cat > b/01-workflow.md <<EOF\nx\nEOF"}}'
check 'existing file may be changed'   0 '{"tool_name":"Write","cwd":".","tool_input":{"file_path":"b/02-task-sequence.md"}}'
check 'subagent creates workflow'      0 '{"tool_name":"Write","cwd":".","agent_id":"a1","tool_input":{"file_path":"b/01-workflow.md"}}'
check 'other files pass'               0 '{"tool_name":"Write","cwd":".","tool_input":{"file_path":"b/notes.md"}}'
check 'reading a plan file passes'     0 '{"tool_name":"Bash","cwd":".","tool_input":{"command":"cat b/01-workflow.md"}}'
check 'broken input passes'            0 'not json'
DEV_CYCLE_GATES=off check 'switch off' 0 '{"tool_name":"Write","cwd":".","tool_input":{"file_path":"b/01-workflow.md"}}'
exit $fail
