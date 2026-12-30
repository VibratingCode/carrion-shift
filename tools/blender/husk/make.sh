#!/bin/sh
# make.sh <size>   from the full sculpts (full.sh) to what the game loads. Old models are in build/old_models
B="${BLENDER:-/c/Program Files (x86)/Steam/steamapps/common/Blender/blender.exe}"; D=tools/blender/husk; F="CUT|BAKED|thin|hidden|left|ao|NORMAL|EMIT|no hit|Error|error:|line"
"$B" -b --factory-startup -P $D/cut.py 2>&1 | grep -E "$F" && python $D/fit.py && "$B" -b --factory-startup -P $D/bake.py -- ${1:-4096} 2>&1 | grep -E "$F"
