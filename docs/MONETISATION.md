# Gagner de l'argent avec Etsly

Statut : **proposition**, rien n'est décidé (Q3). Les prix sont des hypothèses à tester. Sources : `recherche/2027-01-01-etude.md`.

## Les modèles courants

| Modèle | Exemples | Pour | Contre | Avis |
|---|---|---|---|---|
| Publicité | RPG In Real Life | Simple | Rapporte très peu par joueur, contredit « devenir meilleur », très limité chez les enfants | Non |
| Gratuit + abonnement | Finch, Habitica | Revenu régulier. Finch, même recette, gagnerait autour d'un million de dollars par mois (estimation) | Il faut du nouveau régulièrement | **Oui, au centre** |
| Essai puis tout payant | Beaucoup d'apps de sport | Environ 8 fois plus de revenu par installation que le gratuit, selon RevenueCat | Moins de joueurs, moins de bouche-à-oreille | À tester plus tard |
| Achat unique | Forest (iPhone), Life Quest Journal | Honnête, rassure | Pas de revenu régulier | **Oui, en option « à vie »** |
| Décoration à l'unité | Jeux de maison | Va très bien avec notre maison | Peu de revenus au début | **Oui, prix en monnaie réelle** |
| Coffres au hasard, monnaie achetée | Jeux free-to-play | Rapporte | 20 M$ d'amende pour l'éditeur de Genshin Impact ; l'Europe surveille | Jamais |
| Écoles, entreprises | | Gros contrats | Vente longue | Plus tard |

## Proposition
- **Gratuit, pour toujours** : le jeu, 3 habitudes, le retour sans punition. Aider ne doit pas être payant.
- **Etsly Plus**, environ 4,99 € par mois ou 29,99 € par an, et 59,99 € à vie : tous les parcours, plus de pièces et de styles, bilan de la semaine.
- **Packs de décoration**, environ 2,99 €, prix affiché en euros.
- Ce qui vient de la vraie vie, l'élan et les objets souvenirs, **ne s'achète jamais**. C'est le cœur de l'app.

## Ordre de grandeur, pas une promesse
RevenueCat observe pour les apps gratuites un revenu médian de 0,38 $ par installation après 60 jours.

| Installations | Revenu à 60 jours, si on est dans la médiane |
|---|---|
| 1 000 | environ 380 $ |
| 10 000 | environ 3 800 $ |
| 100 000 | environ 38 000 $ |

Apple prend 15 % aux petits développeurs inscrits à son programme. Il reste à payer le compte développeur et les impôts.
Conclusion : **la priorité est que les gens restent et en parlent**. Le prix vient après.

**Attention :** un créateur raconte 35 238 installations en 3 ans et seulement 20 abonnés ; ses plus grands fans ne payaient pas (`recherche/2027-01-01-blogs.md`). On vérifie l'envie de payer avant de coder l'achat.

## Règles à respecter
- Catégorie Enfants d'Apple : achats derrière un contrôle parental, pas de publicité ni de mesure d'audience par un tiers.
- Annuler doit être aussi simple que s'abonner. Prévenir avant la fin d'un essai.
- Pas de compte à rebours ni de phrase qui pousse un enfant à acheter.
- Technique : module officiel Godot pour Android seulement. `godot-iap` couvre les deux stores, à vérifier avant usage (ETS-052).
