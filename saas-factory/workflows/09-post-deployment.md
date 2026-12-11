# 09 - Vérifications post-déploiement

1. Confirmer l'URL et la révision/identifiant déployé auprès d'une source réelle.
2. Vérifier la santé, TLS et les parcours critiques sans données de production destructives.
3. Vérifier intégrations essentielles et journaux/alertes sans exposer de secrets ou données personnelles.
4. Comparer la révision en ligne avec celle attendue ; noter les écarts, erreurs et contrôles non exécutés.
5. Documenter vérification, date, environnement et résultat dans `DEPLOYMENT.md` et `STATE.md`.
6. En cas d'échec, appliquer le rollback approuvé si nécessaire ; documenter séparément l'état de la base et les migrations.
7. Ne passer à « livré » qu'avec la checklist de fin complète ; sinon annoncer l'étape exacte.
