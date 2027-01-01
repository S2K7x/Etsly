# Roadmap

On passe à la suite quand le critère est atteint, pas à une date. Une tâche : un identifiant `ETS-…`, un seul endroit, ici.

- **Qui** : `Claude` (faisable seul, même la nuit), `Shai`, `Ensemble`.
- **État** : `prêt`, `en cours`, `à valider`, `bloqué` (dire par quoi), `fait`.
- La routine de nuit ne prend que des lignes `Claude` + `prêt`, de haut en bas.

## Étapes

| Étape | Résultat | On continue si | État |
|---|---|---|---|
| 0 à 4 | Base, pièce, journée, semaine, vie de 18 à 20 ans | Code et vérifications faits ; essais avec joueurs **non faits** | à valider |
| 5. Bêta du jeu | Le jeu tient chez de vrais joueurs | 14 jours sans bug bloquant, 10 joueurs | bloqué : joueurs |
| 6. Cadrage « vraie vie » | Public, concept et prix choisis | Q3 et Q4 décidées (Q1 : 15-25 ans, fait) | en cours |
| 7. Prototype d'habitude | Matin, soir, un objet qui grandit | 3 personnes sur 5 encore là au jour 14 | bloqué : étape 6 |
| 8. Premier parcours complet | 30 jours de missions reliées à la maison | 30 % des testeurs tiennent leur habitude à 30 jours (objectif à ajuster) | |
| 9. Argent | Etsly Plus et packs, achats testés | Règles des stores et avis juridique vérifiés | |
| 10. Sortie | iPhone et Android, fiche, page web | Accord de Shai | |
| 11. Croissance | Une chaîne qui amène des joueurs sans payer | Une nouvelle installation coûte moins que ce qu'elle rapporte | |

## Tâches

### Maintenant
| ID | Tâche | Qui | État | Réussi quand |
|---|---|---|---|---|
| ETS-005 | Choisir le premier parcours à tester (Q4) | Ensemble | prêt | Écrit dans `DECISIONS.md` |
| ETS-002 | Jouer 5 min sur un vrai téléphone : son, fluidité, clarté | Shai | en cours, sur iPhone | 3 remarques notées |
| ETS-003 | Vérifier le nom Etsly (marque proche : Etsy) | Ensemble | prêt | Avis d'un professionnel, ou autre nom |
| ETS-004 | Mettre le jeu en ligne par lien web | Shai | bloqué : plus tard, choix de Shai | Le lien s'ouvre sur un téléphone |
| ETS-006 | Coller 5 discussions Reddit, liste dans `recherche/reddit-a-coller.md` | Shai | prêt | Claude en tire un résumé et des idées |

### Claude peut avancer seul
| ID | Tâche | Qui | État | Réussi quand |
|---|---|---|---|---|
| ETS-010 | Adoucir le début des sons `pas` et `pose` (petit clic) | Claude | à valider | Le premier échantillon est proche de 0, un test le vérifie |
| ETS-011 | Sourcer par pays `proprietaire`, `droits`, `image`, `fiche_paie`, `decouvert`, `parler`, `secours` | Claude | à valider | Source officielle dans `SOURCES.md` pour France et Israël, ou texte corrigé |
| ETS-012 | Écrire le détail du prototype : chantier, « Et toi ? », deux minutes tout de suite (`recherche/2027-01-01-blogs.md`) | Claude | à valider | `docs/specs/prototype-habitude.md`, sans code |
| ETS-013 | Comparer de près 5 concurrents : Finch, Habitica, Forest, Fabulous, Life Quest Journal | Claude | prêt | Un tableau sourcé : boucle, prix, plaintes, ce qu'on fait mieux |
| ETS-014 | Lisibilité : taille des textes, contraste, taille des boutons | Claude | à valider | Aucun défaut dans la partie jouée, en 3 langues et en grands textes |
| ETS-020 | Lecteur d'écran (VoiceOver, TalkBack) : voir ce que Godot 4.7 permet sur téléphone, puis nommer les boutons | Claude | prêt | Réponse sourcée ; un bouton lu à voix haute sur un vrai téléphone |
| ETS-015 | Relire tous les textes anglais, puis hébreux, par lots de 30 | Claude | prêt | Corrections listées ; la relecture par un natif reste à faire |
| ETS-016 | Version iPhone : retirer les demandes vides caméra et photos, remplir celle du micro | Claude | à valider | Aucune demande vide dans l'app fabriquée |
| ETS-017 | Écrire 30 missions « Bouger », chacune avec une version de 2 minutes | Claude | bloqué : Q4 | Relues avec la skill `concevoir-habitude` |
| ETS-018 | Moteur des habitudes dans `regles/`, sans affichage, avec tests | Claude | bloqué : ETS-012 validé | Aucune perte de progrès possible après une absence |
| ETS-021 | Écrans du prototype « Mon coin », selon `specs/prototype-habitude.md` | Claude | bloqué : ETS-012 validé, Q4, ETS-018 | Une journée prend moins de 3 minutes ; 3 langues et grands textes vérifiés |
| ETS-019 | Afficher les numéros d'aide du pays dans `parler` et `secours` (France, Israël, sinon « cherche le numéro de ton pays ») | Claude | bloqué : accord de Shai, car une erreur ici serait grave | Numéros relus par Shai, source officielle de moins de 3 mois |

### Bêta (il faut des personnes)
| ID | Tâche | Qui | État | Réussi quand |
|---|---|---|---|---|
| ETS-030 | 5 jeunes jouent une semaine de jeu | Shai | bloqué : plus tard, choix de Shai | Au moins 3 rejouent sans qu'on leur demande |
| ETS-031 | 10 personnes extérieures jouent | Shai | bloqué : ETS-030 | La moitié revient le lendemain |
| ETS-032 | 14 jours sans bug bloquant | Ensemble | bloqué : ETS-031 | Journal des bugs vide |
| ETS-033 | Relecture de l'hébreu et de l'anglais par des natifs | Shai | en cours, Shai s'en occupe | Corrections intégrées |
| ETS-034 | Relecture des faits de droit, d'argent et de santé | Shai | en cours, Shai s'en occupe | Accord d'une personne compétente |

### Argent et stores
| ID | Tâche | Qui | État | Réussi quand |
|---|---|---|---|---|
| ETS-050 | Choisir le modèle (Q3) | Ensemble | prêt | Écrit dans `DECISIONS.md` |
| ETS-051 | Demander à 20 personnes ce qu'elles paieraient, avec une fausse page de prix | Shai | bloqué : étape 7 | Réponses notées |
| ETS-052 | Essayer un module d'achat Godot, en mode test des stores | Claude | bloqué : ETS-050 | Achat, restauration et annulation testés |
| ETS-053 | Compte Apple payant, clé Android, conditions et confidentialité | Shai | bloqué : ETS-003 | Fiches créées |
| ETS-054 | Avis juridique sur les 15-17 ans, les données et les abonnements | Shai | prêt | Avis écrit |

### Marketing
| ID | Tâche | Qui | État | Réussi quand |
|---|---|---|---|---|
| ETS-070 | Choisir la promesse en une phrase, 3 versions testées | Ensemble | bloqué : Q2 | 10 personnes la répètent avec leurs mots |
| ETS-071 | 10 idées de vidéos courtes autour d'un seul problème | Claude | prêt | Scripts dans `docs/marketing/`, rien de publié |
| ETS-072 | Page web avec liste d'attente | Ensemble | bloqué : Q2 | Accord de Shai avant la mise en ligne |
| ETS-073 | Textes des stores en 3 langues | Claude | bloqué : Q2 | Relus par un natif |

### Idées gardées pour plus tard
Cercle de 3 amis · inviter quelqu'un chez soi · deuxième logement · autres métiers et rêves · pas comptés par le téléphone · widget ·
version pour les écoles · parcours en famille avec un parent.

## Fait
| ID | Tâche | Date |
|---|---|---|
| ETS-001 | Public choisi : 15-25 ans | 2027-01-01 |
| ETS-900 | Jeu jouable de 18 à 20 ans, 3 langues, web, Android et iPhone (simulés) | 2027-01-01 |
| ETS-901 | Nom Etsly dans le jeu, dépôt GitHub, skills, vérification automatique, routine de nuit | 2027-01-01 |
| ETS-903 | Idées des blogs et forums ouverts, triées | 2027-01-01 |
| ETS-902 | Première recherche : habitudes, concurrents, argent, marketing | 2027-01-01 |
