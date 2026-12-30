#!/bin/sh
# usage: tools/exe.sh <exe> parts...   Same parts, played by the exported game, in parallel. HIDE=path of hide.exe (tools/hide.cs) keeps the windows off the screen.
X=$(cygpath -w "$(realpath "$1")"); shift; rm -f $(for q in "$@"; do echo shots/exe/$q.log; done); mkdir -p shots/exe; D=$(cygpath -m "$PWD/shots/exe")
for p in "$@"; do (timeout ${T:-58} $HIDE "$X" --audio-driver Dummy --log-file "$D/$p.log" -- --shots="$D" --part=$p >/dev/null 2>&1; echo "== $p exit $?"; grep -E "fps|PART|PASS|FAIL" shots/exe/$p.log; grep -E "SCRIPT ERROR|SHADER ERROR|Failed loading" shots/exe/$p.log | sort | uniq -c | head -5) & done; wait
