#!/bin/sh
# usage: tools/launcher_maker_test.sh <empty folder>   From v15 to v16: the update, the map maker next to the launcher, and both versions starting. Muted, off the screen.
R=$(cygpath -m "$1"); D=$(cygpath -m "$PWD/shots"); mkdir -p "$R/app/versions/v15" "$R/app/maps" "$R/saves"; cp build/launcher/* "$R/app/"; cp dist/v15/CarrionShift.pck "$R/app/versions/v15/"; printf mine > "$R/app/maps/mine.json"
python -m http.server 8768 --bind 127.0.0.1 --directory dist >/dev/null 2>&1 & P=$!
timeout 110 $HIDE "$(cygpath -w "$R/app/Carrion Shift.exe")" --audio-driver Dummy --log-file "$R/l.log" -- --test_maker --shots="$D" --saves="$R/saves" --list=http://127.0.0.1:8768/versions.json --files=http://127.0.0.1:8768/ "--game=--audio-driver Dummy --position -6000,0 -- --shots=$D --part=title" "--maker=--audio-driver Dummy --position -6000,0 --quit-after 900" >/dev/null 2>&1; echo "exit $?"
kill $P; grep -A3 -E "PASS|FAIL|PART|ERROR" "$R/l.log"; ls -la "$R/app" "$R/app/maps"
