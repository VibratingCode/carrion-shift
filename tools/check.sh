#!/bin/sh
# parse every script on its own, in parallel: tools/check.sh <godot wrapper> [names]
G=$1; shift; for s in ${@:-forge vfx arms relics studio items player horde ui game}; do (timeout 30 sh "$G" --headless --path . --check-only -s res://scripts/$s.gd 2>&1 | grep -A1 "SCRIPT ERROR" | grep -v "^--" | sed 'N;s/\n/ /;s/SCRIPT ERROR: //;s/GDScript::reload//' | grep "scripts/$s.gd" | grep -v depended) & done; wait
