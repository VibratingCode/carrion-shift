#!/bin/sh
# turns freshly baked sculpts into models, a few at a time: tools/bake_models.sh <godot wrapper> kind,kind kind,kind ...
G=$1; shift
for g in "$@"; do timeout 110 sh "$G" --headless --path . -s res://scripts/build_assets.gd -- only=$g 2>&1 | grep -E "ERROR|at:" & done; wait
timeout 100 sh "$G" --headless --path . --import 2>&1 | grep -A4 -E "ERROR|Parse" | head -20
