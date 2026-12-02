#!/usr/bin/env bash
# Check drill.py: verdicts, exit codes, byte-for-byte restore. usage: tests/test_drill.sh
set -uo pipefail
script=$(cd "$(dirname "$0")/../plugins/dev-cycle/skills/task-layout/scripts" && pwd)/drill.py
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
printf 'def allowed(role):\r\n    return role == "owner"\r\n\r\ndef limit():\r\n    return 10\r\n' >m.py
cp m.py m.orig
fail=0
# check <name> <want exit> <want regex> <spec json>
check() {
  out=$(python "$script" - <<<"$4"); rc=$?
  if [ "$rc" = "$2" ] && grep -qE -- "$3" <<<"$out" && cmp -s m.py m.orig
  then echo "ok   $1"; else echo "FAIL $1: exit $rc, restored: $(cmp -s m.py m.orig && echo yes || echo NO)"; echo "$out" | sed 's/^/     /'; fail=1; fi
}
t='python -c \"import m,sys; sys.exit(0 if m.allowed(chr(120)) is False else 1)\"'
check 'caught'                 0 '^caught +\| a ' "[{\"id\":\"a\",\"file\":\"m.py\",\"old\":\"role == \\\"owner\\\"\",\"new\":\"True\",\"test\":\"$t\"}]"
check 'missed'                 1 '^MISSED +\| b ' "[{\"id\":\"b\",\"file\":\"m.py\",\"old\":\"return 10\",\"new\":\"return 11\",\"test\":\"$t\"}]"
check 'old not found'          2 'occurs 0 times'  "[{\"id\":\"c\",\"file\":\"m.py\",\"old\":\"nope\",\"new\":\"x\",\"test\":\"$t\"}]"
check 'expect guards a build error' 2 'a build error' "[{\"id\":\"d\",\"file\":\"m.py\",\"old\":\"return 10\",\"new\":\"return (\",\"test\":\"$t\",\"expect\":\"AssertionError\"}]"
check 'multi-line old on CRLF' 0 '^caught '        "[{\"id\":\"e\",\"file\":\"m.py\",\"old\":\"def allowed(role):\\n    return role == \\\"owner\\\"\",\"new\":\"def allowed(role):\\n    return True\",\"test\":\"$t\"}]"
check 'timeout restores'       2 'timeout'         "[{\"id\":\"f\",\"file\":\"m.py\",\"old\":\"return 10\",\"new\":\"return 11\",\"test\":\"python -c \\\"import time; time.sleep(5)\\\"\",\"timeout\":1}]"
check 'two drills, worst exit' 1 '2 drills; every file restored' "[{\"file\":\"m.py\",\"old\":\"role == \\\"owner\\\"\",\"new\":\"True\",\"test\":\"$t\"},{\"file\":\"m.py\",\"old\":\"return 10\",\"new\":\"return 11\",\"test\":\"$t\"}]"
exit $fail
