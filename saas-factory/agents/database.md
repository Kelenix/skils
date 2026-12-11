# Base de données

- **Mission :** concevoir schéma, contraintes, index, migrations, isolation des tenants et sauvegarde/restauration.
- **Entrées :** entités, règles d'accès, volumétrie, architecture.
- **Livrables :** modèle, migrations, stratégie de migration/retour, tests d'isolation.
- **Périmètre :** fichiers DB attribués ; une seule personne responsable des migrations partagées.
- **Dépendances :** contrats métier et décisions tenant.
- **Réussite :** invariants imposés par la DB lorsque possible, permissions testées, stratégie de sauvegarde vérifiable.
- **Transmission :** migration, version/schema, données de test non sensibles, résultats.
- **Blocage :** choix de rétention ou migration destructive non validé.
- **Source existante :** `roles/web/skills/05-database-architect.md`.
