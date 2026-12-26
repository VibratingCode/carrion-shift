#!/bin/sh
# usage: tools/folk.sh <godot wrapper> <out dir> kinds...   Presses the crew's kits side by side, then photographs them. Muted.
G=$1; D=$2; shift 2
E=$(timeout 30 sh "$G" --headless --path . --check-only -s scripts/folk.gd 2>&1 | grep -A2 -E "SCRIPT ERROR|Parse"); [ -n "$E" ] && { echo "$E"; exit 1; }
for k in "$@"; do (timeout 80 sh "$G" --audio-driver Dummy --path . -s tools/bake_suit.gd -- $k 2>&1 | grep -A3 -E "suit tris|SCRIPT ERROR|SHADER ERROR" | head -12) & done; wait
timeout 50 sh "$G" --audio-driver Dummy --path . -s tools/folkshow.gd -- "$D" full $(echo "$@" | tr ' ' ',') 2>&1 | grep -A3 -E "SCRIPT ERROR|SHADER ERROR" | head
