# Etsly

**Ton personnage vit sa vie dans le jeu. Toi, tu améliores la tienne.**

Etsly est un jeu mobile en pixel art : tu as 18 ans, un matelas, des cartons et un rêve. Travail, loyer, amis, imprévus : tu apprends en vivant les conséquences de tes choix. La suite du projet relie ce jeu à de petites actions dans la vraie vie.

![Écrans du jeu](docs/images/ecrans.png)

## État

Version 0.1.0, **pas encore sortie**. Le jeu de base est jouable en français, anglais et hébreu. La partie « vraie vie » est en préparation. Voir la [roadmap](docs/ROADMAP.md).

## Lancer le jeu

Il faut [Godot 4.7.2](https://godotengine.org/download/archive/) et Python 3, sur Mac ou Linux.

```bash
git clone https://github.com/S2K7x/Etsly.git
cd Etsly
make check
make jouer
```

`make jouer` est prévu pour Mac. Ailleurs, ouvre `project.godot` dans Godot. Si Godot n'est pas dans `/Applications`, indique son chemin : `export GODOT=/chemin/vers/godot`.

## Se repérer

| Dossier | Contenu |
|---|---|
| `fiches/` | Événements, métiers, objets, en 3 langues |
| `regles/` | Les règles du jeu, sans affichage |
| `scenes/` | Ce qu'on voit |
| `outils/pixel/` | Le code qui dessine toutes les images |
| `tests/` | Tests, et un robot qui joue 1 000 vies |
| `docs/` | Vision, décisions, roadmap, recherches |

## Signaler un problème

Un bug ou une idée : ouvre une [issue](https://github.com/S2K7x/Etsly/issues). Une faille de sécurité : lis [SECURITY.md](SECURITY.md).

## Droits

© 2027 S2K7x. Tous droits réservés : le code est visible, mais aucune licence n'autorise à le réutiliser. [GUT](https://github.com/bitwes/Gut), dans `addons/gut/`, garde sa licence MIT.
