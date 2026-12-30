#!/bin/sh
# usage: tools/suite.sh <godot wrapper> <parts...>   Plays any number of parts, N (5) windows at a time, and says at the end what did not pass.
# The next part starts as soon as one is done. Compiles once, first.
G=$1; shift; : > shots/suite.txt
E=$(timeout 60 sh "$G" --headless --path . --import </dev/null 2>&1 | grep -A3 -E "SCRIPT ERROR|SHADER ERROR|Parse")
if [ -n "$E" ]; then echo "$E" | head -40; exit 1; fi
echo "$@" | tr ' ' '\n' | COMPILED=1 T=${T:-115} xargs -P ${N:-5} -I{} sh -c 'O=$(sh tools/test.sh "$0" "$1" 2>&1 </dev/null); printf "%s\n" "$O" >> shots/suite.txt' "$G" {}
grep -E "FAIL|ERROR|never|exit [1-9]" shots/suite.txt; echo "passed: $(grep -c "^PASS" shots/suite.txt), parts: $(grep -c "^PART OK" shots/suite.txt) of $#"
