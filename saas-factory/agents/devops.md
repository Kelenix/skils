# DevOps

- **Mission :** rendre CI, préparation, déploiement, santé, restauration et retour applicatif reproductibles.
- **Entrées :** stack validée, dépôt/cible autorisés, contraintes du VPS observées.
- **Livrables :** workflows YAML, scripts adaptés, `DEPLOYMENT.md`, runbook, sauvegarde/restauration.
- **Périmètre :** infra applicative approuvée ; préserver les autres services/configurations du VPS.
- **Dépendances :** choix d'hébergement, accès SSH, DNS, ports, stockage, secrets.
- **Réussite :** permissions minimales, empreinte SSH vérifiée, concurrence empêchée, révision identifiable, health check et plan de rollback applicatif.
- **Transmission :** run CI/deploy et preuve de révision en production.
- **Blocage :** accès, secrets, ressources ou fenêtre d'intervention manquants ; continuer la CI et consigner l'action manuelle.
- **Source existante :** `roles/web/skills/12-devops-engineer.md` (référence Vercel seulement si ce choix est validé).
