#!/usr/bin/env python3
"""Run mutation drills: apply one edit, run one test command, restore the file, report.

usage: drill.py <spec.json | ->        ("-" reads the spec from stdin, e.g. a heredoc)

The spec is a JSON list; the drills run in order, one at a time:
  [{"id": "AC3 owner check", "file": "internal/x/authz.go",
    "old": "if !isOwner {", "new": "if false {",
    "test": "go test ./internal/x -run TestForbidden -count=1",
    "expect": "FAIL: TestForbidden"}]
"old" must occur exactly once in the file. "expect" is optional: a regular expression the output
must contain, so that a build error does not pass for a caught mutation. "timeout" is optional,
seconds, default 600.

Verdicts: caught (the test failed), MISSED (the test passed on mutated code: a gap in the tests),
ERROR (the drill did not run as written). The file is restored byte for byte after every drill,
also on a timeout or an interrupt. Exit code: 0 all caught, 1 any MISSED, 2 any ERROR.
"""
import json
import re
import subprocess
import sys
import time


def run(d):
    path, test = d["file"], d["test"]
    with open(path, "rb") as f:
        orig = f.read()
    old, new = d["old"].encode(), d["new"].encode()
    if orig.count(old) != 1 and b"\r\n" in orig:  # a CRLF checkout, the spec written with \n
        old, new = old.replace(b"\n", b"\r\n"), new.replace(b"\n", b"\r\n")
    if orig.count(old) != 1:
        return "ERROR", f"`old` occurs {orig.count(old)} times in {path}, need exactly 1", ""
    started = time.time()
    try:
        with open(path, "wb") as f:
            f.write(orig.replace(old, new))
        try:
            p = subprocess.run(test, shell=True, capture_output=True, timeout=d.get("timeout", 600))
            code, out = p.returncode, (p.stdout + p.stderr).decode("utf-8", "replace")
        except subprocess.TimeoutExpired as e:
            return "ERROR", f"timeout after {e.timeout} s", ""
    finally:
        with open(path, "wb") as f:
            f.write(orig)
    info = f"exit {code}, {time.time() - started:.1f} s"
    tail = "\n".join(out.strip().splitlines()[-6:])
    if code == 0:
        return "MISSED", info, tail
    if d.get("expect") and not re.search(d["expect"], out):
        return "ERROR", info + f", output has no /{d['expect']}/ (a build error?)", tail
    return "caught", info, tail


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    src = sys.stdin if sys.argv[1] == "-" else open(sys.argv[1], encoding="utf-8")
    drills = json.load(src)
    worst = 0
    for n, d in enumerate(drills, 1):
        try:
            verdict, info, tail = run(d)
        except (OSError, KeyError) as e:
            verdict, info, tail = "ERROR", f"{type(e).__name__}: {e}", ""
        worst = max(worst, {"caught": 0, "MISSED": 1, "ERROR": 2}[verdict])
        print(f"{verdict:6} | {d.get('id', n)} | {d.get('file', '?')} | {d.get('test', '?')} | {info}")
        for line in tail.splitlines():
            print("       > " + line)
    print(f"{len(drills)} drills; every file restored")
    sys.exit(worst)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    main()
