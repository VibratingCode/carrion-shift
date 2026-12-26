#!/bin/sh
# usage: tools/suit.sh <godot wrapper> <out dir>   Presses the marine's armour, then photographs him. Muted.
G=$1; D=$2; for f in scripts/suit scripts/smith tools/bake_suit tools/marineshow; do (E=$(timeout 25 sh "$G" --headless --path . --check-only -s $f.gd 2>&1 | grep -A2 -E "SCRIPT ERROR|Parse"); [ -n "$E" ] && echo "$E" > "$D/err_$(basename $f)") & done; wait
if ls "$D"/err_* >/dev/null 2>&1; then cat "$D"/err_*; rm "$D"/err_*; exit 1; fi
timeout 50 sh "$G" --audio-driver Dummy --path . -s tools/bake_suit.gd 2>&1 | grep -E "suit tris|SCRIPT ERROR|SHADER ERROR|res://" | head -20
timeout 40 sh "$G" --audio-driver Dummy --path . -s tools/marineshow.gd -- "$D" 2>&1 | grep -E "SCRIPT ERROR|SHADER ERROR|res://" | head
