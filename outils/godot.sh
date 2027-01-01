#!/bin/sh
# Lance Godot avec une durée maximale (secondes) : sh outils/godot.sh 120 --headless --path . …
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
T=$1; shift
exec perl -e 'alarm shift; exec @ARGV' "$T" "$GODOT" "$@"
