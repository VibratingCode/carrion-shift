#!/bin/sh
# compile check, then photograph every item: tools/sheet.sh <godot wrapper>
E=$(timeout 40 sh "$1" --headless --path . --import 2>&1 | grep -A3 -E "SCRIPT ERROR|Parse"); if [ -n "$E" ]; then echo "$E" | head -${LINES_MAX:-30}; exit 1; fi
timeout 45 sh "$1" --path . -s res://tools/sheet.gd -- "$(cygpath -m "$PWD/shots")" 2>&1 | grep -E "tris|SCRIPT|ERROR.*(shader|mesh)|at: .*gd|res://" | head -50
