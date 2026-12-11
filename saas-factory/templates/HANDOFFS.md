# Transmissions développeur -> QA

## Format requis

- ID tâche / incrément :
- Responsable :
- Exigences et critères à vérifier :
- Résumé de l'implémentation :
- Révision testable (commit/branche/état local) :
- Lancement exact et prérequis :
- Tests déjà exécutés + résultats observés :
- Données/services réels ou mocks identifiés :
- Limites connues / non vérifiable :
- Fichiers/composants touchés :
- Statut : `READY_FOR_QA`

## Exemple

- ID : `T-014`, connexion et isolation du tableau de bord.
- Révision : `abc1234` (branche `feature/dashboard`).
- Lancement : `pnpm dev`; seed de test `pnpm db:seed:test`.
- Critères : membre connecté voit son espace ; visiteur redirigé ; tenant B ne lit aucune donnée tenant A.
- Déjà exécuté : `pnpm test dashboard`, 8 réussis, code de sortie 0.
- À vérifier : scénario E2E des deux tenants et refus visiteur.
- Limites : email remplacé par un adaptateur local, fournisseur de test non configuré.
