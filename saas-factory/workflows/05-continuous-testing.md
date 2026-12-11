# 05 - QA continue

L'orchestrateur relit les handoffs après chaque incrément ou tâche achevée ; pour chaque nouveau handoff `READY_FOR_QA`, démarrer QA immédiatement si les capacités permettent de déléguer, sinon l'exécuter ensuite dans la même session. Aucun mécanisme automatique n'est présumé par la seule présence d'un statut.

QA vérifie la révision exacte et les critères : tests unitaires/intégration/contrat/E2E selon risque, erreurs/validation, rôles et isolation multi-tenant, responsive/accessibilité, paiements/webhooks/idempotence si utilisés, absence de régression. Utiliser les services de test réels quand l'accès existe ; sinon identifier précisément le mock et l'étape non vérifiable.

Consigner chaque contrôle et sortie réelle dans `TEST-REPORT.md`. Succès : `DONE` avec preuve. Échec : anomalie assignée, tâche `CHANGES_REQUESTED`, correction puis retest et régressions pertinentes. Après le nombre de tentatives configuré dans `PROJECT.md`, bloquer le point, expliquer et continuer les tâches indépendantes.
