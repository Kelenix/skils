# 08 - GitHub Actions et VPS

Lire `agents/devops.md`, `PROJECT.md` et la configuration VPS observée. Ne choisir Docker, systemd, PM2, proxy ou autre qu'après inspection et décision documentée. Sur serveur partagé, cartographier les ports, services, ressources, chemins et stockages existants ; préserver leur état.

Le pipeline CI applique les contrôles nécessaires : lint, types, tests, build. Le CD ne démarre que sur branche/tag explicitement autorisé et après succès CI. Appliquer permissions minimales, utilisateur SSH dédié, empreinte d'hôte épinglée/vérifiée, verrou anti-concurrence, artefact/revision identifiables, migration prudente, health check et procédure de rollback applicatif.

Prévoir DNS, TLS, ports, stockage, ressources, journaux, sauvegardes/restauration. Ne jamais désactiver la vérification SSH. Après configuration manuelle : vérifier authentification et noms de secrets, puis absence de données sensibles dans Git ; pousser uniquement selon autorisation déjà inscrite ; suivre le workflow et vérifier la révision déployée ainsi que les parcours publics critiques.

Si accès, GitHub, secrets ou SSH manquent, ajouter une action manuelle et continuer les travaux locaux possibles. N'annoncer aucun déploiement sans preuve externe observée.
