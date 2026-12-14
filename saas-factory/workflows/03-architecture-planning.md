# 03 - Architecture et planification

Après validation, lire le dépôt et les rôles experts utiles. Décrire dans `ARCHITECTURE.md` composants, flux, données/tenants, contrats API, identité, secrets, observabilité, migrations, sauvegardes, exploitation et compromis. Consigner chaque décision structurante avec alternatives et statut dans `DECISIONS.md`.

Découper en incréments verticaux, puis en lots, aux tailles repères de `roles/common/16-work-breakdown.md`, et construire le graphe des dépendances dans `TASKS.md`. Avant parallélisation, stabiliser API/types/schéma/conventions et attribuer un responsable par fichier partagé. Affecter uniquement des tâches indépendantes et limiter la concurrence aux capacités observées. À défaut, exécuter les mêmes rôles séquentiellement.

Une tâche `READY` satisfait `checklists/definition-of-ready.md`. Les actions utilisateur sont ajoutées à `MANUAL-ACTIONS.md` une seule fois ; noter explicitement les tâches qui continuent.
