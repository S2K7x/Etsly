---
name: ecrire-fiche
description: Écrit, corrige ou traduit le contenu du jeu (événements, métiers, découvertes, textes de l'interface) en français, anglais et hébreu. À utiliser dès qu'un texte affiché ou un fichier de fiches/ ou trad/ui.src change.
---
1. Format et effets : `docs/FICHES.md`. Vérifier que l'idée n'existe pas déjà : `grep -n "^# " fiches/evenements.txt fiches/metiers_situations.txt`.
2. Écrire en français, tutoiement, deux phrases de situation au plus. Trois personnes différentes feraient trois choix différents.
3. Garder un choix possible avec 0 pièce. Montrer une conséquence, ne pas donner de leçon.
4. Fait d'argent, de droit ou de santé : source officielle dans `docs/SOURCES.md`, et « ça dépend du pays » si besoin.
5. Traduire dans `fiches/en/` et `fiches/he/` : même identifiant, même ordre. Hébreu au pluriel ou à l'infinitif. Interface : `trad/ui.src`, puis `python3 outils/trad.py`.
6. `make rapide`, puis `make robot` : l'événement arrive, et l'équilibre tient. Finir par `make check`.

Une traduction de Claude reste « à relire par un natif ».
