# Écrire une fiche

Un événement (`fiches/evenements.txt`, ou `metiers_situations.txt` pour le travail) :

```
# identifiant | personne | réglages et conditions
T Titre
? La situation, en deux phrases.
- {condition} Le choix | effets | Ce qui se passe.
```

**Personne** : `rosa`, `noam`, `lina`, `adler`, `inconnu` ou `-`.
**Réglages** : `une` (une seule fois), `suivi` (arrive seulement après un autre), `poids:10` (fréquence), `attente:45` (jours avant de revenir), `metier:cuisine`.
**Conditions** : `jour>=5`, `mois>=2`, `argent>=60`, `energie<28`, `proches<38`, `comp:soin>=2`, `contrat:assurance`, `!contrat:stream`, `objet:frigo_vieux`, `epargne>=38`, `reve:veto`, `job`.

| Effet | Sens |
|---|---|
| `a-12` `e+5` `m-3` `p+4` | argent, énergie, moral, proches |
| `t-1` | prend un moment de la journée |
| `c:cuisine+4` | compétence |
| `lien:noam+5` | lien avec une personne |
| `perf+1` | avis de l'équipe |
| `dette+60` | à rembourser |
| `n:credit` | ajoute une découverte au carnet |
| `k:tel` / `xk:tel` | commence / arrête un contrat ; `k:stream:1` = un mois offert |
| `ep+60` / `ep-38` | met dans le coussin / en prend (ajouter `{epargne>=38}`) |
| `o:chat` | donne un objet |
| `d:nom` / `xd:nom` | pose / retire un souvenir |
| `s:suite@3` | suite dans 3 jours ; `s:a/b@3` en tire une au hasard |
| `h:50:si_oui:si_non` | 50 % de chance, tout de suite |
| `nuit` | la journée s'arrête |

Ensuite : traduire dans `fiches/en/evenements.txt` et `fiches/he/evenements.txt` (même identifiant, même ordre, seulement `choix | résultat`), puis `make check`. Un oubli bloque la vérification.

Un test refuse un choix moins bon qu'un autre sur tous les points.

**Avant de garder une fiche** : est-ce que trois personnes feraient trois choix différents ? Sinon, la réécrire.
