#!/bin/sh
# usage: tools/launcher_build.sh <godot wrapper>   Checks the scripts, then exports to build/launcher. Only needed when the launcher itself changes.
E=$(timeout 40 sh "$1" --headless --path launcher --import 2>&1 | grep -A2 -E "SCRIPT ERROR|SHADER ERROR"); if [ -n "$E" ]; then echo "$E"; exit 1; fi
B=$(sed -n 's/^const BUILD := \([0-9]*\).*/\1/p' launcher/main.gd); mkdir -p build/launcher; E=$(timeout 60 sh "$1" --headless --path launcher --export-release Windows "../build/launcher/Carrion Shift.exe" 2>&1 | grep -A2 -E "^ERROR|SCRIPT ERROR"); if [ -n "$E" ]; then echo "$E"; exit 1; fi
echo "{\"build\": $B}" > build/launcher.json; echo "launcher build $B"
