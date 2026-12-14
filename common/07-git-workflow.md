# 07 - Workflow Git

> Historique propre et lisible. Rôle pilote : `release-manager` / DevOps.

## Branches

- `main` : toujours déployable. Jamais de commit direct.
- `develop` (optionnel sur petits projets) : intégration.
- `feat/<sujet>`, `fix/<sujet>`, `chore/<sujet>`, `docs/<sujet>` : branches de travail courtes.

## Commits - Conventional Commits

```
type(scope): résumé à l'impératif, ≤ 72 caractères

Corps optionnel : le POURQUOI du changement.
```

Types : `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`, `perf`, `build`, `ci`.

- **Un commit = un changement cohérent.** Pas de commit fourre-tout.
- Le message décrit l'intention, pas le diff.
- Message sobre : pas d'emoji, pas de tiret long, pas de résumé à rallonge (voir
  `[[13-anti-ai-slop]]`).
- Pas de secret, pas de fichier généré (`/build`, `/.next`, `node_modules`) dans les commits.

## Qui commite et pousse

`main` ne change que par pull request. Sur les branches de travail, le choix se fait dans
l'INTAKE (section "Préférences de décision") ; sans réponse, c'est `CLAUDE`.

- `CLAUDE` : chaque lot vérifié devient un commit, poussé aussitôt sur la branche de
  l'incrément. La pull request s'ouvre en brouillon au premier lot (`gh pr create --draft`),
  pour que la CI tourne à chaque push, et passe prête (`gh pr ready`) quand l'incrément est
  complet.
- `MOI` : Claude réalise les lots de l'incrément, puis demande un seul feu vert pour
  l'ensemble, pas un par lot ; il crée alors un commit par lot et pousse.
- Jamais de force-push : une branche déjà poussée ne se réécrit pas, elle reçoit de nouveaux
  commits.

## Pull Requests

- Petites, focalisées, avec description : contexte, ce qui change, comment tester. Taille
  repère : environ 400 lignes modifiées, hors fichiers générés (`[[16-work-breakdown]]`).
- CI verte obligatoire (tests + lint + typecheck + build).
- Au moins une revue (`code-reviewer`) avant merge.
- Merge en **squash** par défaut pour garder un historique linéaire et lisible.

## Qui fusionne

Claude amène chaque pull request jusqu'au point où elle peut être fusionnée : CI verte, revue
`code-reviewer` passée, description à jour. Jusque-là, elle reste son travail. Qui la fusionne
ensuite dans `main` se règle dans l'INTAKE (section "Préférences de décision") ; sans réponse,
c'est `MOI`.

- `MOI` : Claude ne fusionne pas et n'active pas la fusion automatique. Dans
  `PROJECT_STATE.md`, la pull request passe à l'état `toi` ("PR 12" puis "à toi : fusionner")
  et entre dans la colonne "PR à fusionner" du bloc "À toi" ; Claude le dit en une phrase dans
  son message, puis avance sans l'attendre (section "Branches empilées").
- `CLAUDE` : Claude fusionne lui-même, en squash, dès que la CI et la revue sont vertes. La
  fusion revient quand même à l'utilisateur, à l'état `toi`, dans trois cas : la pull request
  touche les paiements, l'authentification ou les droits ; elle contient une migration qui
  supprime des données ; elle met en production des changements que des utilisateurs réels
  verront. Quand `main` se déploie tout seul (Vercel sur le web), ce dernier cas vaut pour
  chaque fusion, une fois le produit lancé.
- Après la fusion, l'incrément passe à `fait`, avec la pull request comme preuve
  ("fait : PR 12 fusionnée"). Une fusion que GitHub refuse (protection de branche, revue
  humaine exigée) ne se contourne pas : la pull request passe à `toi`, avec ce qui manque.
- Sans dépôt distant, la fusion se fait en local (`git merge --squash`) et suit le même choix.

## Branches empilées : ne pas attendre une fusion

Quand l'incrément suivant dépend d'une pull request qui attend sa fusion, il démarre quand même :

1. Sa branche part de celle de l'incrément en attente :
   `git switch -c feat/<suivant> feat/<précédent>`.
2. Sa pull request s'ouvre en brouillon avec la branche précédente pour base : elle ne montre
   que ses propres changements, et la CI la teste.
3. Une correction demandée sur la pull request précédente se fait sur sa branche, puis passe
   dans la suivante par `git merge feat/<précédent>`.
4. Après la fusion de la précédente : `git fetch`, puis `git merge origin/main` dans la branche
   suivante, et push. Quand la branche fusionnée est supprimée, GitHub fait viser `main` aux
   pull requests qui l'avaient pour base ; sinon `gh pr edit <numéro> --base main`.

Deux incréments d'avance au plus. Au-delà, Claude avance sur ce qui ne dépend pas des pull
requests en attente, et le rappelle dans le bloc "À toi" de `PROJECT_STATE.md`.

## Fichiers de gouvernance versionnés

- `.gitignore` adapté (web / Flutter).
- `.github/workflows/` : pipelines CI/CD.
- `CHANGELOG.md` mis à jour à chaque release (versionnage **SemVer** : MAJOR.MINOR.PATCH).
- `.github/PULL_REQUEST_TEMPLATE.md` si le projet grandit.

## Règles de sécurité Git

- Activer la protection de `main` (pas de force-push, PR obligatoire), tâche manuelle
  utilisateur si nécessaire (voir `docs/manual-tasks.md`).
- Si un secret a fuité dans l'historique : le **révoquer immédiatement**, puis nettoyer
  l'historique. Ne jamais se contenter de le supprimer dans un commit suivant.

## Hooks (qualité automatique)

- `pre-commit` : format + lint + typecheck.
- `pre-push` (ou CI) : tests.
- Les hooks ne sont jamais contournés (`--no-verify`) sans accord explicite.
