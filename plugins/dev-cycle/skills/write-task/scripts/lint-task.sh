#!/usr/bin/env bash
# lint-task.sh <task file>...  Mechanical checks on a task file; prints file:line: rule per finding, exit 1 if any.
# Rules: no file:line references, no test or PASS counts, no record sections, no duplicate criteria section, runaway size.
# A line that starts with "note:" is advice for one content pass; it does not fail the lint and names no size to reach.
rc=0
emit() { [ -n "$1" ] && { printf '%s\n' "$1"; rc=1; }; }
for f in "$@"; do
  emit "$(grep -n -E '[A-Za-z0-9_./-]+\.(go|py|ts|tsx|js|md|sh|json|sql|toml|ya?ml):[0-9]+' "$f" | cut -d: -f1 | sort -un | sed "s|^|$f:|; s|\$|: line reference (anchor by path and symbol)|")"
  emit "$(grep -n -i -E '(exactly|prints|expect(s|ed)?|reads?) `?[0-9]+`?( |$)|[0-9]+ (passed|PASS|tests? pass|files? changed)' "$f" | cut -d: -f1 | sort -un | sed "s|^|$f:|; s|\$|: count of tests, files or output lines (state the check, not the number)|")"
  emit "$(grep -n -E '^## (Execution record|Validation record|Result|Validation|Validation plan|Tests and validation)$' "$f" | cut -d: -f1 | sed "s|^|$f:|; s|\$|: record or duplicate-criteria section (records go to evidence/, checks go into Acceptance criteria)|")"
  # The size note fires above what tasks of that kind reach on their own (measured: 18 KB without a hard
  # signal, 24 KB with one), so it marks an exception. A size shown to the agent becomes a target to trim to.
  size=$(wc -c < "$f"); soft=30000; grep -q -E '^signals:[[:space:]]*\[[[:space:]]*\]' "$f" && soft=20000
  if [ "$size" -gt 40000 ]; then emit "$f:1: $size bytes, more than 40000: the file restates code or the plan"
  elif [ "$size" -gt "$soft" ]; then echo "note: $f is long for its kind. Read it once for code that only this task's developer reads and for text that restates the plan or the card; remove what you find. Do not trim to a size."
  fi
done
exit $rc
