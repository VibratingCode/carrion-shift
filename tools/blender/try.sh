#!/bin/sh
# usage: tools/blender/try.sh <godot wrapper> <size> names...   Remaster, bring in, and photograph next to the old ones: shots/cmp_<name>.png
G=$1; s=$2; shift 2; mkdir -p build/rm build/old; for n in "$@"; do sh tools/blender/run.sh $s $n & done
for n in "$@"; do [ -f shots/beast_${n}_old.jpg ] || old="$old $n"; done
[ -n "$old" ] && timeout 100 sh "$G" --audio-driver Dummy --position -6000,0 --path . -s res://tools/beasts.gd -- "$PWD/shots" res://models old $old 2>&1 | grep -E "ERROR|rror" | head -4; wait
timeout 100 sh "$G" --headless --path . -s res://tools/remaster_in.gd -- res://build/rm "$@" 2>&1 | grep -E "ERROR|rror" | head
timeout 100 sh "$G" --audio-driver Dummy --position -6000,0 --path . -s res://tools/beasts.gd -- "$PWD/shots" res://build/rm new "$@" 2>&1 | grep -E "ERROR|rror" | head -4
python - "$@" <<'P'
import sys
from PIL import Image
for n in sys.argv[1:]:
    a=[Image.open(f'shots/beast_{n}_{t}.jpg') for t in('old','new')]; o=Image.new('RGB',(2700,1800)); o.paste(a[0],(0,0)); o.paste(a[1],(0,900)); o.resize((1650,1100),Image.LANCZOS).save(f'shots/cmp_{n}.png')
P
