#!/bin/sh
# Vérification complète. Une seule erreur suffit à tout arrêter.
# RAPIDE=1 : traductions, compilation et tests unitaires seulement (quelques secondes).
set -u
cd "$(dirname "$0")/.."
RATE=0
T=$(mktemp -d)
etape() { printf '%-34s' "$1"; }
ok() { echo "ok  $1"; }
rate() { echo "RATÉ"; sed 's/^/    /' "$2" | tail -${3:-25}; RATE=1; }

etape "Traductions de l'interface"
if python3 outils/trad.py >"$T/a" 2>&1; then ok "$(cat "$T/a")"; else rate x "$T/a"; fi

etape "Import et compilation"
sh outils/godot.sh 90 --headless --path . --import >"$T/b" 2>&1; C=$?
if [ $C -ne 0 ] || grep -qE 'SCRIPT ERROR|Parse Error|^ERROR' "$T/b"; then rate x "$T/b"; else ok ""; fi

etape "Tests unitaires"
sh outils/godot.sh 120 --headless --path . -s addons/gut/gut_cmdln.gd >"$T/c" 2>&1; C=$?
# GUT ignore en silence un fichier de test cassé : on compte les fichiers et on refuse les erreurs.
ATTENDU=$(ls tests/unitaires/test_*.gd | wc -l | tr -d ' ')
LU=$(sed 's/\x1b\[[0-9;]*m//g' "$T/c" | awk '/^Scripts /{print $2}')
if [ $C -ne 0 ] || [ "$LU" != "$ATTENDU" ] || grep -qE 'SCRIPT ERROR|Parse Error|Ignoring script' "$T/c"; then rate x "$T/c" 40; else ok "$(sed 's/\x1b\[[0-9;]*m//g' "$T/c" | awk '/^Passing Tests/{print $3}') tests"; fi

if [ -z "${RAPIDE:-}" ]; then
etape "1 000 vies simulées"
if sh outils/godot.sh 200 --headless --path . -s tests/robot.gd -- ${VIES:-1000} >"$T/d" 2>&1 && ! grep -q 'SCRIPT ERROR' "$T/d"; then ok ""; else rate x "$T/d"; fi

# Le dernier passage reprend l'anglais, aux mots les plus longs, en grands textes.
for P in fr en he en+; do
  L=${P%+}; G=; [ "$P" = "$L" ] || G=1
  etape "Partie jouée à l'écran ($P)"
  if GROS=$G LANGUE=$L JOURS=8 sh outils/godot.sh 170 --headless --path . res://tests/parcours.tscn >"$T/e" 2>&1 && grep -q "Parcours $L : ok" "$T/e" && ! grep -qE 'SCRIPT ERROR|^ERROR' "$T/e"; then ok ""; else rate x "$T/e"; fi
done

etape "3 000 appuis au hasard"
G=$(date +%s)
if GRAINE=$G SINGE=25 sh outils/godot.sh 70 --headless --path . res://tests/singe.tscn >"$T/f" 2>&1 && grep -q '^Singe.*ok' "$T/f" && ! grep -q 'SCRIPT ERROR' "$T/f"; then ok ""; else rate x "$T/f"; echo "  pour rejouer : GRAINE=$G"; fi

fi
rm -rf "$T"
if [ $RATE -eq 0 ]; then echo "${RAPIDE:+RAPIDE : }TOUT EST BON"; else echo "ÉCHEC"; fi
exit $RATE
