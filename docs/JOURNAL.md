# Journal (le plus récent en bas)

## 2027-01-01 — Première bêta jouable (0.1.0)
- Fait : pièce, décoration, 41 objets, 5 métiers, 4 rêves, 3 villes, 100 fiches, sauvegarde, sons, français, anglais, hébreu.
- Trouvé par le robot : un événement sans choix gratuit ; trop d'argent trop vite. Corrigés.
- Trouvé par les tests : un fichier de test cassé passait inaperçu. La vérification le bloque maintenant.
- Non fait : essai sur un vrai téléphone, Android, tests avec des joueurs.

## 2027-01-01 — Relecture par un second agent, puis corrections
- Aucun blocage trouvé, mais 20 remarques. Corrigé : salaire perdu en changeant de travail ; impossible de manger sans argent ; choix prudents réservés aux riches ; mois « gratuit » facturé ; coussin impossible à reprendre ; billet annulable qu'on ne pouvait pas annuler ; 13 choix perdants partout ; sauvegarde fragile si l'appareil est plein.
- Ajouté : 10 tests, un robot qui tape au hasard, le mois où le rêve est réalisé (médiane 16 sur 24 pour un joueur réfléchi).
- Reste : relecture des textes hébreux par une personne dont c'est la langue.

## 2027-01-01 — Le jeu tourne sur Android et iPhone (émulateur et simulateur)
- Android : APK fabriqué, joué, 7 000 gestes au hasard sans plantage, partie gardée après coupure et mise à jour. Une seule autorisation : la vibration.
- iPhone : partie complète jouée au simulateur en français et en hébreu, partie gardée après coupure.
- Trouvé seulement en lançant l'app : écran rose sur iPhone (économie de batterie ajoutée le jour même) ; bouton « retour » d'Android qui fermait le jeu, puis reculait de deux écrans. Corrigés, avec tests.
- Sons mesurés : aucun saturé, mais musique trop faible (crête -28 dB). Musique remontée de 7 dB, effets de 3 dB. À confirmer à l'oreille.
- Reste : vrais téléphones, son à l'oreille, fluidité, joueurs.

## 2027-01-01 — Le jeu devient Etsly
- Nom changé dans le jeu, l'identifiant d'app (`app.etsly.beta`) et les fichiers produits.
- Nouvelle direction de Shai : aider la personne dans sa vraie vie. Recherche faite, proposition dans `VISION.md`, rien n'est codé.
- Ajouté : roadmap unique, skills, protections, vérification sur GitHub, routine de nuit.
- Limite : Reddit refuse l'accès à Claude ; les avis viennent d'autres sources.

## 2027-01-01 — Sons sans clic, demandes iPhone, public choisi
- `pas` et `pose` commençaient à 17 % et 31 % du volume maximum : montée de 3 ms ajoutée. Un test refuse tout son qui commence ou finit brusquement.
- iPhone : demandes caméra et photos retirées. Le micro garde un texte, car le moteur Godot contient la fonction ; une demande vide arrête maintenant la fabrication.
- Shai a choisi le public : 15-25 ans.
- Blogs et forums ouverts lus, car Reddit est bloqué. Trois idées retenues pour le prototype : chantier choisi par le joueur, « Et toi ? » le soir, deux minutes tout de suite.
- Sept textes de droit, d'argent et d'aide sourcés pour la France et Israël. Deux corrigés : découvert et fiche de paie.
- Sources relues directement. Shai joue seul pour l'instant, sur iPhone ; `make ios` règle l'équipe Apple du Mac sans l'écrire dans le dépôt.
- Lisibilité : boutons d'au moins 44 points, choix bloqués plus contrastés, onglets jamais coupés. Le test joue maintenant à la taille d'un iPhone et refuse ces défauts.

## 2027-01-02 — Le prototype d'habitude, sur le papier
- Écrit : `specs/prototype-habitude.md` (écrans, textes, règles, cas limites, test sur 14 jours). Rien n'est codé.
- Essayé : la règle des morceaux sur toutes les suites de 14 jours, et la place des 15 objets dans la pièce (216 états). La relecture a montré qu'il faut une place fixe par objet.
- Attend Shai : l'accord sur ce document, Q4, et « Mon coin » dans une pièce à part plutôt que dans celle de la vie.
