#!/bin/sh
# usage: tools/launcher_test.sh <empty folder>   Plays the launcher against a little local server: update, offline, damaged files, old versions. Muted.
R=$(cygpath -m "$1"); D=$(cygpath -m "$PWD/shots"); mkdir -p "$R/app/versions/v5" "$R/saves"; cp build/launcher/* "$R/app/"; cp dist/v5/CarrionShift.pck "$R/app/versions/v5/"; echo x > "$R/saves/carrion.cfg"
python -c "import json;d=json.load(open('dist/versions.json',encoding='utf8'));json.dump(dict(format=1,versions=d['versions'][:7]),open('dist/test7.json','w'))"
python -m http.server 8767 --bind 127.0.0.1 --directory dist >/dev/null 2>&1 & P=$!
timeout 100 $HIDE "$(cygpath -w "$R/app/Carrion Shift.exe")" --audio-driver Dummy --log-file "$R/l.log" -- --test --shots="$D" --pic="$(cygpath -m "$PWD/launcher/pics/v15.jpg")" --saves="$R/saves" --list=http://127.0.0.1:8767/test7.json --files=http://127.0.0.1:8767/ "--game=--audio-driver Dummy -- --shots=$D --part=title" >/dev/null 2>&1; echo "exit $?"
kill $P; grep -A3 -E "PASS|FAIL|PART|ERROR" "$R/l.log"; ls -la "$R/app/versions" "$R/app/versions/v7"; fsutil hardlink list "$(cygpath -w "$R/app/Carrion Shift.exe")"
