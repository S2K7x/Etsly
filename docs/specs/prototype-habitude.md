# Prototype d'habitude : le détail (ETS-012)

Statut : **proposition à valider par Shai** (2027-01-02). Rien n'est codé. Idées d'origine : `../VISION.md` et `../recherche/2027-01-01-blogs.md`.

**But :** savoir si une vraie action par jour, qui construit un coin de pièce, fait revenir 5 personnes pendant 14 jours.

## Shai décide
| Question | Proposition | Pourquoi |
|---|---|---|
| Q4 : quelle habitude ? | « Bouger ». Ce document la prend **comme exemple** ; seuls les textes marqués (Q4) changent sinon | Facile à répondre le soir |
| Où se construit le coin ? | Dans une pièce à part, « Mon coin », ouverte depuis l'écran de titre | La pièce de la vie est déjà pleine de meubles, et « Nouvelle vie » l'efface. Un vrai progrès ne doit pas s'effacer |
| Un rappel sur le téléphone ? | Non, pas dans ce test | Il faut une permission et un module en plus. On le dira en lisant les résultats |

## Une journée
| Moment | Ce qui se passe | Durée |
|---|---|---|
| Première fois | Une action de 2 minutes, **avant tout réglage**. Puis choisir un coin, une action et un moment | 4 min, dont 2 à bouger |
| N'importe quand | « Mon coin » montre l'action du jour, le coin en chantier et la semaine | 10 s |
| Après l'action, ou le soir | Le personnage raconte sa journée, puis demande : « Et toi ? » | 30 s |

Répondre est possible toute la journée. Il n'y a pas d'étape obligatoire le matin.

## Les écrans

### 1. Première action
- Le personnage est dans une pièce vide. Un tapis transparent est au sol.
- Texte (Q4) : « On commence petit. Lève-toi et marche 2 minutes, je t'attends. » Dessous : « Assis ou debout, à ta façon. Si ça fait mal, arrête. »
- Boutons : « C'est parti », « Pas maintenant ».
- Pendant : un compte à rebours de 2 minutes et le bouton « C'est fait », utilisable tout de suite. On ne vérifie pas.
- Après : « Merci d'être là. Voilà le premier morceau. » Le choix du coin s'ouvre, et le morceau se pose.
- « Pas maintenant » : mêmes choix, aucun morceau, aucun reproche.

### 2. Choisir
Trois pages, un seul choix par page. Tout peut être changé plus tard, sans rien perdre.

1. **Le coin.** « Qu'est-ce qu'on construit ? » Chaque coin est montré fini, en transparence.
2. **L'action (Q4).** « Qu'est-ce que tu veux faire ? »

   | Action | Version de 2 minutes |
   |---|---|
   | Marcher 10 minutes | Marcher 2 minutes |
   | Danser sur 3 chansons | Danser 2 minutes |
   | M'étirer 10 minutes | M'étirer 2 minutes |

3. **Le moment.** « Tu le fais quand ? » : en me levant, après les cours ou le travail, après un repas, en rentrant, un autre moment.

### 3. Mon coin
- En haut : « Aujourd'hui : après un repas, marcher 10 minutes. » Dessous, plus petit : « Journée chargée ? 2 minutes comptent autant. »
- Au centre : la pièce. Les morceaux posés sont en couleur, ceux du coin choisi qui manquent sont transparents.
- En bas : la semaine, 7 cases. Un jour fait a une icône ; les autres restent neutres, jamais rouges. À partir de 3 : « 3 jours cette semaine. C'est une semaine réussie. »
- Boutons : « Raconter ma journée », « Changer », « Retour ».

### 4. Et toi ?
- Le personnage dit la phrase du jour (liste plus bas), puis « Et toi ? »
- Trois boutons de même taille et de même couleur : « C'est fait », « En petit », « Pas aujourd'hui ».
- « C'est fait » et « En petit » : le morceau se pose sous les yeux du joueur.
- « Pas aujourd'hui » : le personnage répond et l'écran se ferme. Ni explication demandée, ni bouton pour insister. La réponse peut encore devenir « C'est fait » jusqu'à la fin de la journée.
- Pas de texte libre : rien de personnel n'est enregistré.

### 5. Et hier ?
Si la veille n'a pas de réponse, cette question vient d'abord, une seule fois : « On ne s'est pas vus hier. C'était fait ? » Mêmes trois boutons, plus « Passer ». On ne remonte jamais plus loin qu'hier.

### 6. Jour 14
« Ça fait 14 jours. Voilà ce que tu as construit. » Puis : « Tu veux continuer ? » Oui : tout reste ouvert, avec les morceaux qui manquent. Non : l'app arrête de demander, et le coin reste là.

## Les règles
1. **Une journée** va de 4 h du matin à 4 h le lendemain, à l'heure du téléphone. Une réponse par journée.
2. **Un jour fait donne 1 morceau.** « En petit » compte autant que « C'est fait ».
3. **Un retour donne 2 morceaux** : c'est un jour fait dont la veille ne l'était pas. Le tout premier jour donne 1.
4. **Rien ne se perd**, jamais, quelle que soit l'absence.
5. Un coin compte 5 morceaux. Un coin fini : le joueur choisit le suivant. Un morceau gagné en trop attend ce choix.
6. Changer de coin garde les morceaux déjà posés dans l'autre.
7. La première action compte comme le jour 1.
8. Aucun hasard, aucune pièce du jeu gagnée, aucun classement, aucun partage.

| Sur 14 jours | Morceaux |
|---|---|
| Tous les jours | 14 |
| Un jour sur deux | 13 |
| 3 fois par semaine, espacées | 11 |
| 3 jours de suite par semaine | 7 |
| Une fois par semaine | 3 |

Vérifié en essayant toutes les suites possibles de 1 à 14 jours : on n'a jamais plus de morceaux que de jours passés, et dire « c'est fait » un jour de plus n'en fait jamais perdre. Sauter un jour exprès ne rapporte donc rien.
**À surveiller :** à nombre de jours égal, des jours espacés rapportent plus que des jours de suite. C'est voulu (le retour compte), mais un testeur peut trouver cela étrange.

## Les trois coins
Seulement des dessins qui existent déjà. L'ordre finit par l'objet le plus visible. Les 15 objets tiennent ensemble dans la pièce : essayé avec les règles de placement du jeu, dans les 6 ordres possibles.

| Coin | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| Sport | `tapis_yoga` | `plante` | `horloge` | `enceinte` | `velo` |
| Musique | `tapis_rond` | `affiche` | `fauteuil` | `guitare` | `synthe` |
| Lecture | `tapis` | `lampadaire` | `tableau` | `biblio` | `canape` |

Ces objets se vendent aussi dans la boutique du jeu. Les vrais « objets souvenirs », impossibles à acheter, demandent de nouveaux dessins : après le test.

## Les phrases du personnage
Une par jour, dans l'ordre, puis on recommence. Aucune ne juge.

1. « J'ai fait brûler les pâtes. Deux fois. »
2. « J'ai retrouvé une chaussette que je croyais perdue. »
3. « Le voisin chante faux. Il chante fort, aussi. »
4. « J'ai dit bonjour à un chien. Il a dit bonjour aussi. »
5. « J'ai attendu le bus. Il était déjà passé. »
6. « J'ai rangé un tiroir. Un seul. »
7. « J'ai appelé Rosa. Elle a parlé une heure. »
8. « La pluie est arrivée pile quand je sortais. »
9. « J'ai goûté un truc vert. Je ne sais toujours pas ce que c'était. »
10. « J'ai déplacé une plante. Puis je l'ai remise. »
11. « Noam m'a raconté une blague. J'ai compris une heure après. »
12. « J'ai cherché mes clés. Elles étaient dans ma main. »
13. « Je n'ai rien fait de spécial. C'était bien. »
14. « J'ai regardé par la fenêtre plus longtemps que prévu. »

| Situation | Réponses, à tour de rôle |
|---|---|
| Fait | « Ah, je vois la différence ici. » · « Tiens, un morceau de plus. » · « On avance. » |
| En petit | « Petit, ça compte pareil. » · « Deux minutes, c'est posé. » |
| Retour | « Te revoilà. Deux morceaux d'un coup. » |
| Pas aujourd'hui | « D'accord. Rien ne bouge ici. » · « Ça marche. À demain. » · « OK. Moi non plus, pas tout. » |
| Coin fini | « Il est fini. Regarde-moi ça. On fait quoi après ? » |

Ces textes sont la source française. L'anglais et l'hébreu (pluriel ou infinitif) s'écrivent avec le code, dans `trad/ui.src`.

## Les cas limites
| Cas | Ce qui se passe |
|---|---|
| 3 jours ou 3 mois d'absence | Écran normal, sans compter les jours manqués. Une seule question sur hier. Prochain jour fait : 2 morceaux |
| Téléphone verrouillé pendant les 2 minutes | Le temps vient de l'horloge, pas de l'app ouverte. Au retour, c'est fini. L'app ne peut pas sonner écran éteint : ne pas le promettre |
| App fermée pendant les 2 minutes | La première action est proposée de nouveau |
| Date reculée ou voyage | On garde la même journée et on repart de la nouvelle date. Personne n'est bloqué |
| Date avancée | Comme une absence. Tricher ne rapporte rien, donc pas de contrôle |
| Réponse donnée à 1 h du matin | Elle compte pour la veille |
| « Nouvelle vie » | N'efface pas « Mon coin » |
| Pas encore de vie commencée | « Mon coin » marche quand même, avec le personnage de l'écran de titre |
| Fichier abîmé ou appareil plein | Comme pour la vie : copie de secours et message |
| Le joueur veut tout effacer | Un bouton dans Réglages, avec une confirmation |
| Grands textes, hébreu | Mêmes contrôles automatiques que le reste du jeu |

## Pour coder (après l'accord de Shai)
- **ETS-018**, `regles/habitude.gd`, sans affichage. Garder les réponses jour par jour et la liste des morceaux posés. Le nombre de morceaux gagnés se **calcule** depuis les réponses : il ne peut pas se perdre.
- Un fichier à part, `user://habitude.sauvegarde`, avec un numéro de version, écrit avec la même prudence que `Reglages.sauver`.
- **ETS-021**, les écrans. La pièce existe déjà (`Piece`, utilisée par `_vitrine`) ; il manque l'affichage d'un meuble transparent.
- Tests attendus : règles 1 à 7, toutes les suites de 14 jours, recul et avance de date, fichier abîmé, « Nouvelle vie ».

**Pas dans le prototype :** compte, réseau, notification, achat, statistiques, plusieurs habitudes, diplôme, semaine bizarre, témoin.

## Le test
1. Shai l'essaie 3 jours. Si une journée prend plus de 3 minutes ou agace, corriger avant d'inviter quelqu'un.
2. 5 personnes de 15 à 25 ans, 14 jours, avec l'accord d'un parent pour les mineurs (`../TESTS_JOUEURS.md`). On ne les relance pas.
3. Au jour 14, lire les réponses **sur leur téléphone, avec elles**, puis demander :
   - « Raconte-moi la dernière fois que tu l'as fait. »
   - « Tu l'aurais fait sans l'app ? »
   - « Ça t'est arrivé de répondre oui sans l'avoir fait ? »

| Résultat | Décision |
|---|---|
| Au moins 3 sur 5 répondent encore au jour 14 **et** disent avoir fait quelque chose en plus | On continue vers l'étape 8 |
| Ils répondent, mais cochent sans faire | On abandonne le chantier : il récompense l'app, pas la vraie vie |
| Moins de 3 répondent encore | On abandonne cette boucle. Regarder d'abord si c'est un oubli (pas de rappel) ou un manque d'envie |

Cinq personnes ne prouvent rien pour le grand public. Ce test sert à éviter de construire une mauvaise idée.
