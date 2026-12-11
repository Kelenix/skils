# Règles de contribution et d'exécution

- `SKILL.md` est le point d'entrée ; maintenir ses liens relatifs valides.
- Les modèles communs sont en lecture seule pendant un projet. Copier vers `docs/factory/` et modifier seulement les copies projet.
- Ne pas dupliquer les rôles déjà définis dans `roles/web/skills/` et `roles/common/`. Une fiche `agents/` décrit le mandat et le chemin vers la source experte.
- Les états autorisés des tâches sont `TODO`, `READY`, `IN_PROGRESS`, `READY_FOR_QA`, `IN_QA`, `CHANGES_REQUESTED`, `BLOCKED`, `DONE`.
- Les statuts d'action manuelle sont `TODO`, `USER_DONE`, `VERIFIED`, `BLOCKED`.
- Chaque affirmation de test ou de déploiement doit inclure la commande/source, la révision et le résultat observé. Aucun résultat inventé.
- Ne pas écrire de secrets dans les documents, logs ou commandes visibles. Indiquer uniquement le nom du secret, son emplacement sécurisé et sa méthode de vérification.
- Les modifications de dépendances, migrations, contrats partagés et déploiement ont un responsable unique par tâche.
- Ne pas introduire d'agent, d'API, de commande, de watcher ou d'accès réseau supposé. Vérifier sa disponibilité avant usage.
- Ne pas modifier les applications/configurations existantes du VPS hors périmètre autorisé.
