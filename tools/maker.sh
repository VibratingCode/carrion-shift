#!/bin/sh
# usage: tools/maker.sh <godot wrapper>   Builds the map maker and puts it on the desktop. Maps in its folder are left alone.
mkdir -p build/maker; timeout 115 sh "$1" --headless --path . --export-release Maker "build/maker/Carrion Shift Map Maker.exe" || exit 1
mkdir -p "$HOME/Desktop/Carrion Shift Map Maker/maps"; cp build/maker/* "$HOME/Desktop/Carrion Shift Map Maker/"
