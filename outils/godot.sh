#!/bin/sh
# Lance Godot avec une durée maximale (secondes) : sh outils/godot.sh 120 --headless --path . …
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
T=$1; shift
# Godot absent : erreur, jamais un faux « ok ».
exec perl -e 'alarm shift; exec { $ARGV[0] } @ARGV; print STDERR "Godot introuvable : $ARGV[0]\n"; exit 127' "$T" "$GODOT" "$@"
