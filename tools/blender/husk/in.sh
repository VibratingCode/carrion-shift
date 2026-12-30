#!/bin/sh
# in.sh <godot wrapper> <tag>   takes the bake into models/ (press packs it), then holds him up to the light: shots/beast_husk_<tag>.jpg
G=$1; mkdir -p build/husk/rm
sh $G --headless --path . -s res://tools/remaster_in.gd -- res://build/husk/rm husk </dev/null 2>&1 | grep -E "ERROR|^in"
sh $G --headless --path . -s res://tools/blender/husk/bones.gd </dev/null 2>&1 | grep -E "ERROR|^bones"
cp build/husk/rm/husk_*.res models/ && sh $G --headless --path . -s res://tools/press.gd -- res://models husk </dev/null 2>&1 | grep -E "ERROR|pressed"
ls -la models/husk_*
sh $G --path . -s res://tools/beasts.gd -- shots models $2 husk </dev/null 2>&1 | grep -E "SHADER|SCRIPT|shot"
