#!/usr/bin/env bash
# Check lint-task.sh: blocking rules exit 1, the size note exits 0 and names no size. usage: tests/test_lint_task.sh
set -uo pipefail
script=$(dirname "$0")/../plugins/dev-cycle/skills/write-task/scripts/lint-task.sh
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
fail=0
# mk <file> <signals line> <body bytes>
mk() { { printf -- '---\nid: T01\n%s\n---\n' "$2"; head -c "$3" /dev/zero | tr '\0' 'a'; echo; } >"$tmp/$1"; }
# check <name> <want exit> <want output regex, empty = no output> <file>
check() {
  out=$(bash "$script" "$tmp/$4"); rc=$?
  if [ "$rc" = "$2" ] && { [ -z "$3" ] && [ -z "$out" ] || { [ -n "$3" ] && grep -qE -- "$3" <<<"$out"; }; }
  then echo "ok   $1"; else echo "FAIL $1: exit $rc, output: $out"; fail=1; fi
}
mk hard-ok.md   'signals: [authz]' 25000;  check 'hard signal, 25 KB: silent'      0 ''                 hard-ok.md
mk hard-long.md 'signals: [authz]' 31000;  check 'hard signal, 31 KB: note'        0 '^note: '          hard-long.md
mk none-ok.md   'signals: []'      19000;  check 'no signal, 19 KB: silent'        0 ''                 none-ok.md
mk none-long.md 'signals: []'      21000;  check 'no signal, 21 KB: note'          0 '^note: '          none-long.md
printf -- '---\r\nid: T01\r\nsignals: []   # none\r\n---\r\n' >"$tmp/crlf.md"; head -c 21000 /dev/zero | tr '\0' 'a' >>"$tmp/crlf.md"
check 'CRLF and a comment after signals: note' 0 '^note: ' crlf.md
mk missing.md   'status: formed'   25000;  check 'signals missing = hard: silent'  0 ''                 missing.md
mk runaway.md   'signals: [authz]' 41000;  check 'over 40000: fails'               1 'more than 40000'  runaway.md
out=$(bash "$script" "$tmp/hard-long.md"); if grep -qE '[0-9]{4,}' <<<"${out//$tmp/}"; then echo "FAIL the note names a size"; fail=1; else echo "ok   the note names no size"; fi
printf -- '---\nsignals: []\n---\nsee internal/store/repo.go:42\n' >"$tmp/ref.md"
check 'line reference: fails' 1 'line reference' ref.md
exit $fail
