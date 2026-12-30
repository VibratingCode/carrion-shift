#!/bin/sh
# see.sh <npz> <png> <views> [size] [paint]
"${BLENDER:-/c/Program Files (x86)/Steam/steamapps/common/Blender/blender.exe}" -b --factory-startup -P tools/blender/husk/clay.py -- "$@" 2>&1 | grep -E "SHOT|Error|error|line|Trace"
