# 04 - Développement

Prendre une tâche `READY`, vérifier ses dépendances, responsable, fichiers, critères et exigences liées. Implémenter par parcours de bout en bout. Ajouter une dépendance seulement quand la tâche en cours l'exige, selon `roles/common/12-dependency-policy.md`. Ne pas modifier simultanément une migration, un lockfile ou contrat partagé sans coordination avec son propriétaire.

À chaque incrément lançable : exécuter les contrôles pertinents, actualiser `TASKS.md` puis écrire un handoff selon `templates/HANDOFFS.md`. Passer à `READY_FOR_QA` seulement si la révision et les instructions de vérification sont précises. Mettre à jour `STATE.md` à chaque transition de tâche, par modification ciblée (`roles/common/14-live-tracking.md`).

Si une action humaine ou une intégration réelle est requise, la consigner immédiatement. Un mock reste explicitement temporaire et ne prouve pas une intégration réelle.
