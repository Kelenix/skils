# 03 - Règles de documentation

> Documenter au fil de l'eau, jamais à la fin. Rôle pilote : `documentation-engineer`.

## Documents toujours produits

1. **`README.md`** : présentation, prérequis, installation, lancement, scripts, structure.
2. **`.env.example`** : toutes les variables d'environnement, commentées, sans valeurs secrètes.
3. **`docs/architecture.md`** : vue d'ensemble, schémas, choix techniques.
4. **`docs/data-model.md`** : entités, relations, règles d'accès (RLS).
5. **`DECISION_LOG.md`** : décisions structurantes (ADR léger : contexte -> décision -> conséquences).
6. **`docs/manual-tasks.md`** : tâches que **l'utilisateur** doit faire à la main.
7. **`CHANGELOG.md`** : historique des versions (voir `[[07-git-workflow]]`).

La liste s'adapte au profil du projet (`[[11-delivery-speed]]`) : en EXPRESS, l'architecture et
le modèle de données sont des sections de `docs/plan.md`. Les points 1, 2, 5 et 6 sont produits
dans tous les cas.

## Tâches manuelles utilisateur (critique)

Tout ce que Claude **ne peut pas** faire automatiquement est listé dans `docs/manual-tasks.md`,
de façon **propre, structurée et compréhensible par un non-expert** :

```markdown
## Tâche : Créer le projet Supabase
- **Pourquoi** : héberge la base de données et l'authentification.
- **Quand** : avant le premier lancement.
- **Étapes** :
  1. Aller sur https://supabase.com, puis New Project.
  2. Copier l'URL et la clé publiable (`sb_publishable_...`) dans `.env` (variables
     `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`).
- **Coût** : gratuit jusqu'à X ; au-delà, voir tarifs.
- **Vérification** : `npm run dev` démarre sans erreur de connexion.
```

Chaque tâche manuelle indique : **pourquoi, quand, étapes numérotées, coût éventuel, comment vérifier**.

## Style de documentation

- Concise et orientée action. Pas de paragraphes décoratifs, pas d'introduction ni de
  conclusion de remplissage.
- Titres sobres sans emoji, caractères du clavier uniquement (voir `[[13-anti-ai-slop]]`).
- Chaque commande est **copiable-collable** et testée.
- Toute fonction publique / API a une signature documentée (JSDoc / DartDoc) **uniquement**
  si l'intention n'est pas évidente par le nom.
- Captures/schémas en ASCII ou Mermaid quand ça clarifie.
- Fichiers de suivi, journaux et rapports : ce qui a changé, la preuve, la suite. Pas de récit
  ni de sortie de commande recopiée (limites dans `[[14-live-tracking]]`).

## Règle d'or

> Si un nouveau développeur (ou l'utilisateur) ne peut pas lancer et comprendre le projet en
> lisant la doc seule, la doc est incomplète.
