#!/bin/sh
# usage: tools/blender/all.sh <size> names...   Three at a time, which is what the graphics card and memory are comfortable with.
s=$1; shift; printf '%s\n' "$@" | xargs -P 3 -n 1 sh tools/blender/run.sh $s
echo ALL DONE
