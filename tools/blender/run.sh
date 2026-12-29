#!/bin/sh
# usage: tools/blender/run.sh <size> names...   Remasters creatures into build/remaster.
B=${BLENDER:-"/c/Program Files (x86)/Steam/steamapps/common/Blender/blender.exe"}; s=$1; shift
"$B" -b --factory-startup -P tools/blender/remaster.py -- tools/bake/raw build/remaster $s "$@" 2>&1 | grep --line-buffered -E "DONE|layout|device|Error|error|Traceback|File|line|dropped"
