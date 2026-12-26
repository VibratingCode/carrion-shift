#!/bin/sh
# usage: tools/exe.sh <exe> parts...   Same parts, played by the exported game, in parallel.
X=$1; shift; mkdir -p shots/exe; D=$(cygpath -m "$PWD/shots/exe")
for p in "$@"; do (timeout ${T:-58} "$X" --audio-driver Dummy --log-file "$D/$p.log" -- --shots="$D" --part=$p >/dev/null 2>&1; echo "== $p exit $?"; grep -E "fps|PART|PASS|FAIL" shots/exe/$p.log; grep -E "SCRIPT ERROR|SHADER ERROR|Failed loading" shots/exe/$p.log | sort | uniq -c | head -5) & done; wait
