---
name: dessiner
description: Crée ou modifie un dessin en pixel art d'Etsly (meuble, personnage, icône, décor). À utiliser pour tout changement visuel du jeu, car les images sont fabriquées par du code.
---
1. Les dessins sont dans `outils/pixel/`. `assets/*.png` et `assets/dessins.json` sont fabriqués : ne jamais les retoucher.
2. Partir du meuble existant le plus proche. Un meuble = 4 côtés, 3 couleurs, la place occupée au sol.
3. `make dessins`, puis lancer la scène `tests/vitrine.tscn` et regarder chaque côté.
4. Même lumière, mêmes contours et même palette que le reste. Lisible à la taille d'un téléphone.
5. `git diff --stat assets` : seuls les fichiers attendus ont changé.
6. Montrer l'image à Shai. Un nouveau dessin n'entre dans le jeu qu'après son accord.
