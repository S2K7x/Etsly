#!/bin/sh
# Installe Godot sur Linux (session cloud, GitHub). Ne touche à rien sur un Mac.
set -e
[ "$(uname -s)" = Linux ] || { echo "Seulement pour Linux"; exit 0; }
V=4.7.2-stable
SOMME=cadd3204e728a35d3f13adb7fd0d7902636b79f6b95c40c265eb73b6c35329e4
B="$HOME/.local/bin"; mkdir -p "$B"
if [ ! -x "$B/godot" ]; then
  T=$(mktemp -d)
  curl -fsSL --retry 3 -o "$T/g.zip" "https://github.com/godotengine/godot/releases/download/$V/Godot_v${V}_linux.x86_64.zip"
  echo "$SOMME  $T/g.zip" | sha256sum -c - >/dev/null || { echo "Fichier Godot inattendu : arrêt"; exit 1; }
  python3 -m zipfile -e "$T/g.zip" "$T"
  install -m 755 "$T/Godot_v${V}_linux.x86_64" "$B/godot"
  rm -rf "$T"
fi
"$B/godot" --version
echo "Ensuite : export GODOT=$B/godot"
