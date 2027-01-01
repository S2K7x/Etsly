#!/bin/bash
# Quand Claude veut s'arrêter : si le jeu a changé, lance la vérification rapide. Bloque 2 fois au plus par session.
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
GODOT="${GODOT:-}"
for g in "$GODOT" /Applications/Godot.app/Contents/MacOS/Godot "$HOME/.local/bin/godot"; do [ -n "$g" ] && [ -x "$g" ] && { GODOT=$g; break; }; GODOT=; done
etat=.claude/.etat; mkdir -p "$etat"
suivis=(regles scenes fiches trad/ui.src tests project.godot assets)
empreinte=$( { git rev-parse HEAD; git status --porcelain -- "${suivis[@]}"; git diff HEAD -- "${suivis[@]}"; } 2>/dev/null | shasum | cut -c1-40)
[ -z "$(git status --porcelain -- "${suivis[@]}" 2>/dev/null)" ] && exit 0
[ "$(cat "$etat/vert" 2>/dev/null)" = "$empreinte" ] && exit 0
if [ -z "$GODOT" ]; then echo '{"systemMessage":"Godot absent : rien n’a été vérifié. Dans le cloud : sh outils/installe_linux.sh"}'; exit 0; fi
export GODOT
session=$(python3 -c 'import json,sys; print(json.load(sys.stdin).get("session_id","x"))' 2>/dev/null)
if sortie=$(RAPIDE=1 sh outils/verifie.sh 2>&1 </dev/null); then echo "$empreinte" > "$etat/vert"; rm -f "$etat/essais-$session"; exit 0; fi
n=$(( $(cat "$etat/essais-$session" 2>/dev/null || echo 0) + 1 )); echo $n > "$etat/essais-$session"
if [ $n -gt 2 ]; then echo '{"systemMessage":"La vérification échoue toujours : ce travail n’est PAS vérifié."}'; exit 0; fi
printf '%s' "$sortie" | tail -40 | python3 -c 'import json,sys; print(json.dumps({"decision":"block","reason":"La vérification rapide échoue. Corrige le code, pas le test. Si tu n’y arrives pas, dis-le clairement.\n"+sys.stdin.read()}))'
