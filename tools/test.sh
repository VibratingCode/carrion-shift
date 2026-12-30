#!/bin/sh
# usage: tools/test.sh <godot wrapper> [parts...]  Compiles first; then plays each part in its own window, in parallel.
G=$1; shift
[ -n "$COMPILED" ] || E=$(timeout 40 sh "$G" --headless --path . --import 2>&1 | grep -A3 -E "SCRIPT ERROR|SHADER ERROR|Parse")
if [ -n "$E" ]; then echo "$E" | head -40; exit 1; fi
D=$(cygpath -m "$PWD/shots")
for p in "$@"; do (timeout ${T:-55} sh "$G" --audio-driver Dummy --path . -- --shots="$D" --part=$p > shots/$p.log 2>&1; echo "== $p exit $?"; if grep -q "Nonexistent function .go." shots/$p.log; then echo "FAIL $p: its test file did not load"; fi; grep -E "fps|PART|PASS|FAIL|never" shots/$p.log; grep -A3 -E "SCRIPT ERROR|SHADER ERROR" shots/$p.log | sort | uniq -c | sort -rn | head -${LINES_MAX:-14}) & done; wait
