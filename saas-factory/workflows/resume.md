# Reprendre un projet

1. Lire `STATE.md`, `PROJECT.md`, `DECISIONS.md`, tâches et actions manuelles.
2. Inspecter l'état réel des fichiers, Git (branche, révision, status), exécutions/pipelines et services accessibles. Ne supposer aucun agent, commande ou déploiement encore actif.
3. Comparer la révision courante avec les révisions testées ; invalider une preuve seulement si les changements la rendent obsolète.
4. Revalider les capacités qui changent entre sessions dans `CONFIGURATION.md`.
5. Réconcilier le statut écrit avec les preuves présentes. Corriger l'état qui serait périmé. Condenser un journal devenu long selon `roles/common/14-live-tracking.md`, sans perdre ce qui est encore ouvert.
6. Choisir la prochaine tâche autorisée prête ; poursuivre les tâches indépendantes des blocages.
7. Actualiser la prochaine action et les nouvelles preuves. En l'absence d'exécution persistante configurée, une interruption nécessite cette procédure de reprise.
