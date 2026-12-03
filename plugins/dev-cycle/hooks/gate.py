#!/usr/bin/env python3
"""PreToolUse gate of the dev-cycle plugin (Claude Code). Reads the hook JSON on stdin.
Exit 2 rejects the tool call and shows stderr to the model; exit 0 lets it pass.

Gates:
1. An Agent call for dev-cycle:worker or dev-cycle:consilium-member must pass `model`.
   Without it the agent inherits the session's model and the roles table is not applied.
   `fable` passes only with DEV_CYCLE_DEEP=on: the deep tier is the owner's choice.
   A worker whose TAG says stage=execute, validate or fix runs on the everyday tier: the
   task file has had its passes. `opus` there passes only with DEV_CYCLE_STRONG_EXEC=on.
2. A dev-cycle:worker brief must carry the TAG line, which run-report.py joins on.
3. The main session does not create a bundle's planning files (00-02, tasks/TNN-*.md):
   the cycle runs each stage in a subagent. Edits of an existing file pass.

DEV_CYCLE_GATES=off turns every gate off.
"""
import json
import os
import re
import sys

PLAN = r"(?:0[0-2]-(?:interaction-scenarios|workflow|task-sequence)|tasks[\\/]T\d+-[^\\/\s\"']*)\.md"
TAG = re.compile(r"^TAG\s+bundle=\S+\s+task=\S+\s+stage=(\S+)", re.M)
EVERYDAY = ("execute", "validate", "fix")


def check(d):
    tool, inp = d.get("tool_name"), d.get("tool_input") or {}
    if tool == "Agent":
        kind = inp.get("subagent_type", "")
        if kind not in ("dev-cycle:worker", "dev-cycle:consilium-member"):
            return None
        missing = []
        if not inp.get("model"):
            missing.append("the `model` parameter (your choice inside the role's row of the roles table: "
                           "`sonnet` for simple work, `opus` for harder work; "
                           "pass `effort` too)")
        tag = TAG.search(inp.get("prompt", "")) if kind == "dev-cycle:worker" else None
        if kind == "dev-cycle:worker" and not tag:
            missing.append("the brief line `TAG      bundle=<bundle dir> task=<Tnn|-> stage=<stage>`")
        if inp.get("model") == "fable" and os.environ.get("DEV_CYCLE_DEEP") != "on":
            return ("`fable` runs only on the owner's explicit request (DEV_CYCLE_DEEP=on). "
                    "Send the call again with `opus`.")
        if (tag and tag.group(1) in EVERYDAY and inp.get("model") == "opus"
                and os.environ.get("DEV_CYCLE_STRONG_EXEC") != "on"):
            return (f"stage={tag.group(1)} runs on `sonnet`: the task file has had its passes "
                    "(`high` for validation, `medium` otherwise). Send the call again with `sonnet`. "
                    "`opus` here is the owner's switch DEV_CYCLE_STRONG_EXEC=on.")
        if missing:
            return "this Agent call lacks " + " and ".join(missing) + ". Send the call again with it."
        return None
    if d.get("agent_id"):  # a subagent: the stage's own writer
        return None
    if tool == "Write":
        paths = [inp.get("file_path", "")]
    elif tool in ("Bash", "PowerShell"):
        paths = re.findall(r">\s*[\"']?([^\s\"'|;&]+)", inp.get("command", ""))
    else:
        return None
    for p in paths:
        if re.search(PLAN + "$", p) and not os.path.exists(os.path.join(d.get("cwd", ""), p)):
            return (f"the coordinator does not write {os.path.basename(p)} itself. Run the stage in a "
                    "subagent with the role, model and effort of the stage table, then check its result.")
    return None


def main():
    if os.environ.get("DEV_CYCLE_GATES") == "off":
        return 0
    try:
        reason = check(json.load(sys.stdin))
    except Exception:  # a broken gate must not block work
        return 0
    if reason:
        sys.stderr.write("dev-cycle gate: " + reason + "\n")
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
