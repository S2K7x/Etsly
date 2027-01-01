# Etsly

Jeu mobile en pixel art isométrique : un simulateur de vie de 18 à 20 ans, pour les 15-25 ans. Il doit devenir une app qui aide la personne à progresser dans sa **vraie** vie. Godot 4.7.2, GDScript, sans réseau. Shai décide ; lui parler en français simple.

## Par où commencer

- `docs/DECISIONS.md` prime sur tout. Une question ouverte ne se tranche pas sans Shai.
- `docs/ROADMAP.md` : la seule liste de tâches. Toute idée ou tâche nouvelle y va.
- `docs/VISION.md`, `docs/MONETISATION.md`, `docs/MARKETING.md` : propositions. `docs/recherche/` : ce qui a déjà été cherché.
- Le travail courant suit une skill : `point`, `livrer`, `ecrire-fiche`, `dessiner`, `essayer`, `rechercher`, `verifier-regles`, `concevoir-habitude`, `marketing`, `travail-de-nuit`.

## Commandes

| Commande | Résultat attendu |
|---|---|
| `make rapide` | traductions, compilation, tests unitaires : `RAPIDE : TOUT EST BON` (quelques secondes) |
| `make check` | 9 lignes « ok » puis `TOUT EST BON` (environ 3 min), obligatoire avant une pull request |
| `make robot` | 1 000 vies simulées, écrit `rapports/robot.md` |
| `make photos L=he` | captures de tous les écrans dans `rapports/photos` (sur le Mac) |
| `make jouer` / `make web` / `make android` / `make ios` | lancer ou fabriquer ; détails dans la skill `essayer` |

Dans le cloud : `sh outils/installe_linux.sh`, puis `export GODOT="$HOME/.local/bin/godot"`.

## Où est quoi

- `fiches/` : le contenu (français = source ; `en/` et `he/` = textes seuls). Format : `docs/FICHES.md`.
- `regles/` : les règles, sans affichage. Même graine = même vie.
- `scenes/` : l'écran. `ui.gd` fabrique les éléments, `jeu.gd` est l'écran de jeu.
- Fabriqués par du code, jamais à la main : `assets/*.png`, `assets/sons/`, `trad/ui.csv`.

## Règles

- Tutoiement. Aucun adjectif genré pour le joueur. Hébreu au pluriel ou à l'infinitif.
- Aucun choix ne doit être « le bon » évident. Un test refuse un choix pire que les autres partout. Pas de morale.
- Chaque événement garde un choix possible avec 0 pièce. Le choix prudent n'est jamais réservé aux riches.
- Un fait de santé, d'argent ou de droit a une source dans `docs/SOURCES.md`.
- Pas de compte, de publicité, d'achat, de statistiques envoyées ni de réseau tant que Q3 est ouverte dans `DECISIONS.md`.
- Lisible sur téléphone : texte de 21 au moins, contraste de 4,5, bouton de `UI.DOIGT` au moins. `tests/parcours.gd` le refuse sinon.
- Tout texte affiché passe par `UI.T(...)` et existe dans `trad/ui.src`.
- Le dépôt est **public** : aucun secret, aucune donnée personnelle, aucun nom de testeur.
- Ne jamais affaiblir un test pour le faire passer.

## Git

Une branche et une pull request par tâche ; Shai fusionne. Jamais de push forcé. Rien n'est publié, envoyé ou payé sans l'accord de Shai pour cette action.

## Pièges connus

- `outils/verifie.sh` ne doit jamais dire « ok » si Godot ne s'est pas lancé. Le tester avec `GODOT=/rien make check`.
- `var x := d.truc < 3` ne compile pas (`d` est un dictionnaire) : écrire le type.
- GUT ignore en silence un fichier de test cassé : `outils/verifie.sh` compte les fichiers.
- Un signe absent de la police (✓, →, U+202F) devient un carré sur le web. Un test le refuse : utiliser une icône.
- Le simulateur iPhone de Godot n'existe qu'en x86_64, refusé par iOS 26 : `outils/simulateur.sh` contourne cela pour les essais.
- Économie de batterie (`low_processor_mode`) : écran rose sur iPhone, donc coupée là-bas.
- Android envoie le signal « retour » deux fois par appui (voir `principal.gd`).
- Rester en Godot 4.7.2 tant que GUT n'annonce pas la 4.8.
