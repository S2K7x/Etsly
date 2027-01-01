---
name: livrer
description: Mène une tâche d'Etsly du début à la fin sans rien oublier (comprendre, coder, vérifier, relire, noter). À utiliser pour toute tâche ETS-… de la roadmap, un bug ou une fonction demandée par Shai.
---
1. **Chercher l'existant** dans `docs/ROADMAP.md`, `docs/DECISIONS.md`, `docs/recherche/` et le code. Tâche absente : l'ajouter avec le prochain identifiant libre.
2. Écrire le critère de réussite. S'il touche à une question ouverte de `DECISIONS.md`, demander à Shai avant de coder.
3. Bug : d'abord un test qui échoue pour la bonne raison. Puis corriger le code, pas le test.
4. `make rapide` pendant le travail, `make check` à la fin (`TOUT EST BON`).
5. Changement visible : `make photos L=fr` puis `L=he`, et **regarder** les images. `project.godot`, export ou entrée tactile : skill `essayer`.
6. Agent `relecteur` sur le changement. Corriger ce qui est vrai.
7. Mettre à jour l'état dans `ROADMAP.md`, une entrée dans `JOURNAL.md`, `CHANGELOG.md` si un joueur le voit.
8. Une branche, des petits commits clairs, une pull request. Shai fusionne.

Dire clairement ce qui n'a pas été vérifié.
