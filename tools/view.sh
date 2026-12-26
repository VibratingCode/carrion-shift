#!/bin/sh
# usage: tools/view.sh <godot wrapper> <out dir> ids...   Muted product shots of the guns, three windows at a time.
G=$1; D=$2; shift 2; cd "$(dirname "$0")/.."
for f in smith guns arms; do E=$(timeout 25 sh "$G" --headless --path . --check-only -s scripts/$f.gd 2>&1 | grep -A2 -E "SCRIPT ERROR|SHADER ERROR|Parse"); [ -n "$E" ] && { echo "$E" | head -24; exit 1; }; done
a=""; b=""; c=""; i=0; for x in "$@"; do case $((i%3)) in 0) a="$a $x";; 1) b="$b $x";; 2) c="$c $x";; esac; i=$((i+1)); done
for g in "$a" "$b" "$c"; do [ -n "$g" ] && (timeout 55 sh "$G" --audio-driver Dummy --path . -s tools/view.gd -- "$D" $g 2>&1 | grep -E "triangles|SCRIPT ERROR|SHADER ERROR|res://" | sort | uniq -c | head -20) & done; wait
