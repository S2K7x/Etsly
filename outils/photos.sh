#!/bin/sh
# Joue le parcours dans une fenêtre et garde les captures : sh outils/photos.sh dossier [langue] [taille]
mkdir -p "$1"; rm -rf "$1"/${2:-fr}_*.png
PHOTOS="$1" LANGUE="${2:-fr}" sh outils/godot.sh 150 --path . --resolution "${3:-450x900}" res://tests/parcours.tscn 2>&1 | grep -v -e '^Godot' -e OpenGL -e '^$'
