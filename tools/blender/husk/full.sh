#!/bin/sh
# full.sh : the sculpt at full size. body and head apart, and a coarse one the light bodies are cut from
D=tools/blender/husk
[ -n "$1" ] || set -- body head low
for p in "$@"; do case $p in body) a=1.2;; head) a="0.7 -.11 1.41 .03 .11 1.9 .36";; low) a=1.9;; esac; PART=$p python $D/sculpt.py $a && [ $p = low ] || PART=$p python $D/paint.py; done; echo FULL DONE
