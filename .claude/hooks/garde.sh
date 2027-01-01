#!/bin/bash
# Avant une commande ou une modification : refuse ce que ce projet n'autorise jamais, et dit quoi faire à la place.
entree=$(cat)
lire() { python3 -c 'import json,sys; print(json.loads(sys.argv[1]).get("tool_input",{}).get(sys.argv[2],""))' "$entree" "$1" 2>/dev/null; }
refuse() { python3 -c 'import json,sys; print(json.dumps({"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":sys.argv[1]}}))' "$1"; exit 0; }
commande=$(lire command); fichier=$(lire file_path)

if [[ "$commande" =~ git([[:space:]]+-C[[:space:]]+[^[:space:]]+)?[[:space:]]+push ]]; then
  [[ "$commande" =~ [[:space:]](-f|--force|--force-with-lease)([[:space:]=]|$) || "$commande" =~ push.*[[:space:]]\+[A-Za-z0-9_/-]+ ]] &&
    refuse "Push forcé interdit. Pousse normalement sur une branche et ouvre une pull request."
  if [ "$CLAUDE_CODE_REMOTE" = "true" ]; then
    branche=$(git -C "${CLAUDE_PROJECT_DIR:-.}" branch --show-current 2>/dev/null)
    # « main » écrit en clair, ou push sans nom de branche alors qu'on est sur main.
    nue='push([[:space:]]+(-[^[:space:]]+|origin|HEAD))*[[:space:]]*($|[;&|])'
    [[ "$commande" =~ push.*[[:space:]:/]main([[:space:]]|$|[;\&|]) ]] || { [ "$branche" = main ] && [[ "$commande" =~ $nue ]]; } &&
      refuse "Dans le cloud, on ne pousse jamais sur main. Utilise une branche claude/… et une pull request."
  fi
fi
case "$fichier" in
  */assets/*.png|*/assets/dessins.json) refuse "Image fabriquée par le code. Modifie outils/pixel/ puis lance « make dessins » (skill dessiner)." ;;
  */assets/sons/*.wav) refuse "Son fabriqué par le code. Modifie outils/sons.js puis lance « make sons »." ;;
  */trad/ui.csv) refuse "Fichier fabriqué. Modifie trad/ui.src puis lance « python3 outils/trad.py »." ;;
esac
exit 0
