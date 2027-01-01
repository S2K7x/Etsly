# Plan de développement : simulateur de vie après 18 ans

- Statut : plan d'origine, suivi pour les étapes 0 à 4. La suite est dans `ROADMAP.md`, qui prime.
- Date : 2027-01-01
- Nom : Etsly depuis le 2027-01-01

## 1. Ce qu'on construit

Un jeu mobile en pixel art isométrique. On crée un personnage de 18 ans, on décore son logement, on choisit un rêve et on vit ses journées. Budget, contrats, arnaques, métiers, sommeil, entraide : on les apprend en subissant les conséquences de ses choix, sans leçon.

**La question qui guide tout : est-ce qu'on a envie de jouer un jour de plus ?**

| Sujet | État |
|---|---|
| Simulateur de vie après 18 ans, personnage à déplacer, maison à personnaliser | Décidé par Shai |
| Des choses qu'on n'apprend pas forcément à l'école, et un jeu qui peut grandir | Décidé par Shai |
| Pixel art dessiné par du code, Blender en secours | Proposé, essai fait dans `essai-pixel/` |
| Public : 12-15 ans d'abord | Proposé |
| 1 jour = environ 2 minutes, 7 jours = un « mois » avec loyer | Hypothèse, à tester à l'étape 2 |
| Les jeunes ont envie de ce jeu | Hypothèse, à tester à l'étape 3 |

## 2. Les étapes

On ne passe à la suite que si le critère est atteint. Pas de dates : les essais avec des jeunes décident du rythme.

| Étape | Ce qu'on peut faire | On continue si |
|---|---|---|
| **0. Base** | Le projet s'ouvre, se teste et se publie en une commande | La vérification complète passe, et une page vide s'ouvre sur un téléphone |
| **1. La pièce** | Marcher en touchant le sol, placer, tourner et recolorer des meubles | Shai y joue 5 minutes sur son téléphone sans être gêné |
| **2. Une journée** | 3 ou 4 actions, un imprévu, dormir, voir les conséquences | Deux journées de suite ne se ressemblent pas |
| **3. Une semaine** | Un métier, un salaire, des factures, un loyer, 20 événements | **Essai avec 5 jeunes : au moins 3 rejouent sans qu'on leur demande** |
| **4. La vie, 18-20 ans** | 5 métiers, environ 60 événements, rêves, amis, sauvegarde, tutoriel | 10 joueurs extérieurs, et au moins la moitié reviennent le lendemain |
| **5. Bêta** | Version iPhone et Android, sons, français, anglais et hébreu | Aucun bug bloquant pendant 14 jours |
| **6. Sortie** | Fiche des stores, prix, page parents | Accord de Shai |

**L'étape 3 est le vrai test.** Si elle échoue, on change les règles et on refait un essai. Après deux essais ratés, on revoit l'idée au lieu d'ajouter du contenu.

Chaque étape ajoute une seule grande inconnue : d'abord le mouvement, puis le rythme, puis l'envie de rejouer, puis la quantité de contenu.

## 3. La boucle d'amélioration continue

### À chaque tâche
Comprendre → écrire le critère de réussite → coder → vérifier → relire → jouer → noter.

Une tâche est finie quand :
- son critère est montré, pas seulement annoncé ;
- la vérification complète passe ;
- une capture ou une courte vidéo montre le résultat ;
- un second agent a relu les changements ;
- le journal et la liste des tâches sont à jour.

### Chaque semaine
1. **Publier** une version jouable par lien web.
2. **Jouer** 15 minutes sur un téléphone.
3. **Observer** un joueur sans l'aider, quand c'est possible.
4. **Trier** : bug, incompris, ennuyeux, demande.
5. **Choisir une seule amélioration principale**, celle qui aide le plus à vouloir jouer un jour de plus.
6. **Comparer** à la semaine suivante : mieux, pareil ou pire ? Si c'est pire, on retire.

### Chaque nuit, à partir de l'étape 2
Un robot joue 1 000 vies sans affichage et signale :
- un métier toujours meilleur que les autres ;
- une vie impossible à gagner ou trop facile ;
- un événement qui n'arrive jamais, ou trop souvent ;
- un choix que personne n'a intérêt à prendre.

Il ne dit pas si le jeu est amusant. Seuls les joueurs le disent.

### Ce qu'on mesure

| Question | Mesure |
|---|---|
| Est-ce amusant ? | Nombre de jours joués sans qu'on le demande |
| Est-ce clair ? | Endroits où le joueur hésite plus de 10 secondes |
| Est-ce utile ? | Le lendemain, le joueur explique une chose apprise avec ses mots |
| Est-ce équilibré ? | Résultats des 1 000 vies |

Rien n'est envoyé en ligne. Pendant les essais, on note à la main, sans nom.

## 4. La technique

| Choix | Raison |
|---|---|
| **Godot 4.7.2** | Déjà installé et déjà utilisé pour Kurawa. La 4.8 est sortie le 10 décembre 2026, mais GUT n'annonce pas encore de version pour elle |
| **GUT 9.7.1** pour les tests | Version prévue pour Godot 4.7, utilisable sans affichage |
| **Web d'abord**, puis iPhone et Android | Un lien suffit pour les essais, comme pour Kurawa |
| **Écran vertical** | La pièce en haut, les actions sous le pouce. À confirmer à l'étape 1 |
| **Sauvegarde sur l'appareil** | Ni compte ni serveur |
| **Vérifications sur le Mac** | Même choix que pour iDay : rien ne tourne sur GitHub |

### Trois parties séparées
1. **Les règles** : argent, temps, énergie, contrats. Elles tournent sans image, donc le robot peut jouer 1 000 vies.
2. **Les fiches** : métiers, objets, contrats, personnes, événements. Ajouter du contenu revient à ajouter un fichier.
3. **L'affichage** : la pièce, le personnage et les boutons.

Chaque vie démarre avec un numéro de tirage. Avec le même numéro et les mêmes choix, on retrouve la même vie, ce qui permet de reproduire un bug.

### Les dessins
Un meuble est décrit une fois en code. Un outil en sort les 4 angles, les couleurs et la place occupée au sol. Shai valide chaque nouveau dessin avant son entrée dans le jeu.

## 5. Le contenu

Chaque événement suit le même chemin : idée → fiche → contrôle automatique → essai → validation de Shai.

Une fiche est refusée si :
- la bonne réponse est évidente ;
- un choix n'a aucun avantage ;
- elle fait la morale ;
- un fait n'a pas de source ;
- elle ne vaut que dans un pays sans le dire ;
- elle ne convient pas à 12 ans.

## 6. Règles pour un jeune public

- Pas de publicité, de chat, de compte, ni d'achat proposé à l'enfant.
- Un adulte responsable donne son accord avant chaque essai avec un jeune.
- Les moins de 13 ans demandent des précautions particulières aux États-Unis (COPPA). Ne rien collecter réduit fortement le risque, mais un point juridique reste à faire avant la bêta.
- Google demande à certains comptes personnels 12 testeurs pendant 14 jours avant la sortie. À vérifier pour le compte de Shai.

## 7. Les risques

| Risque | Réponse |
|---|---|
| Deux projets à la fois | iDay garde la priorité. Une seule tâche en cours sur ce jeu |
| La marche du personnage est laide | Première tâche de l'étape 1. Sinon, essai avec Blender |
| Trop de contenu trop tôt | Pas plus de 20 événements avant l'essai avec les 5 jeunes |
| Un cours déguisé | Retirer la leçon : si la scène n'est plus amusante, la refaire |
| Un jeu lourd sur un petit téléphone | Mesurer la fluidité sur un vrai appareil dès l'étape 1 |

## 8. Les premières tâches

| N° | Tâche | Réussi quand |
|---|---|---|
| 1 | Créer le projet, les tests et la commande de vérification | Un test passe, et un test cassé bloque bien |
| 2 | Publier une page de test | Elle s'ouvre sur un téléphone |
| 3 | Dessiner le personnage de face et de dos, avec ses pas | Shai valide l'animation dans les 4 directions |
| 4 | Afficher la pièce et marcher en touchant le sol | Le personnage contourne les meubles et passe devant ou derrière correctement |
| 5 | Placer, tourner et recolorer un meuble | Impossible de bloquer la porte ou de superposer deux meubles |
| 6 | Sauvegarder la pièce | Elle est identique après fermeture |
| 7 | Mesurer la fluidité | Résultat noté sur un vrai téléphone |

Les tâches 3 et 4 passent avant tout autre contenu : si bouger n'est pas agréable, le reste ne compte pas.

## 9. Organisation du dépôt

Comme iDay, mais plus léger au départ :
- `CLAUDE.md` : règles et commandes
- `docs/` : présentation, étapes, tâches, décisions, recherches, journal
- `regles/`, `fiches/`, `scenes/`, `outils/pixel/`, `tests/`
- deux agents : un qui vérifie en jouant, un qui relit

Les pôles marketing, légal et clients arrivent à l'étape 4, si l'essai avec les jeunes réussit.

## Sources, consultées le 2027-01-01
- [Versions de Godot](https://github.com/godotengine/godot/releases)
- [Versions de GUT et compatibilité](https://github.com/bitwes/Gut)
- [Règle COPPA modifiée](https://www.federalregister.gov/documents/2025/04/22/2025-05904/childrens-online-privacy-protection-rule)
- [Tests demandés par Google Play](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en)
- [Google Play, règles pour les familles](https://support.google.com/googleplay/android-developer/answer/9893335?hl=en)
- [Apple, apps pour enfants](https://developer.apple.com/kids/)
