#!/bin/sh
# usage: tools/suite.sh <godot wrapper> <parts...>   Plays any number of parts, five windows at a time, and says at the end what did not pass.
G=$1; shift; : > shots/suite.txt
echo "$@" | tr ' ' '\n' | xargs -n 5 | while read L; do T=${T:-115} sh tools/test.sh "$G" $L >> shots/suite.txt 2>&1 </dev/null; done
grep -E "FAIL|ERROR|never|exit [1-9]" shots/suite.txt; echo "passed: $(grep -c "^PASS" shots/suite.txt), parts: $(grep -c "^PART OK" shots/suite.txt) of $#"
