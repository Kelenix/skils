# 05 - Database Architect (Drift / SQLite local, Supabase/Postgres en option)

> Phase 3. Conçoit le modèle de données, les migrations et (si cloud) les policies de sécurité,
> pour un logiciel desktop **local-first**. Référence : `../common/04-security-fundamentals.md`.

## Mission
Concevoir un schéma **local SQLite via Drift** normalisé, performant et versionné (migrations
Drift), source de vérité sur la machine de l'utilisateur. Si une **synchro cloud** est requise,
concevoir en plus le schéma Postgres/Supabase et ses policies **RLS**.

## Definition of Ready
- Entités et contrats de repositories connus (System Design) ; besoin de synchro cloud tranché.

## Entrées
- `docs/system-design.md`, entités de l'INTAKE, parcours critiques, besoin (ou non) de cloud.

## Processus (base locale Drift/SQLite, par défaut)
1. **Modéliser** entités/relations/cardinalités -> diagramme ER (Mermaid).
2. **Normaliser** (3NF), dénormaliser seulement sur perf mesurée (ADR).
3. Tables Drift typées : clés primaires, FK avec `REFERENCES`, contraintes (`not null`, `unique`,
   `check`), colonnes `created_at`/`updated_at`. Activer les **foreign keys** (`PRAGMA foreign_keys`).
4. **Migrations** versionnées via `schemaVersion` + `MigrationStrategy` (Drift), testées de la v1
   à la version courante (jamais de perte de données à la mise à jour du logiciel).
5. **Index** sur colonnes filtrées/triées/jointes ; éviter le sur-indexage.
6. **Emplacement du fichier** `.sqlite` via `path_provider` (`getApplicationSupportDirectory`),
   jamais dans le dossier d'installation. Prévoir **sauvegarde/export** et restauration.
7. **Requêtes réactives** (`.watch()`) pour l'UI ; requêtes lourdes hors thread UI si nécessaire.
8. **Chiffrement au repos** si données sensibles (SQLCipher via `sqlcipher_flutter_libs`), clé
   stockée dans le **Credential Manager** Windows (`flutter_secure_storage`).
9. Champs utiles à la **synchro** (`updated_at`, `deleted_at` pour soft delete) si cloud prévu.

## Processus (Postgres/Supabase, seulement si synchro cloud requise)
1. Schéma Postgres miroir : `uuid`, FK, contraintes, `timestamptz`.
2. **RLS activée sur TOUTES les tables** + policies (select/insert/update/delete) : un utilisateur
   n'accède qu'à ses données. **Aucune table sans policy.** Point n°1.
3. Migrations SQL versionnées (`supabase/migrations/`), idempotentes et réversibles.
4. Stratégie de synchro (pull/push, résolution de conflits `updated_at`) définie avec System Design.

## Livrables
- Tables & DAOs Drift (`lib/data/local/`), migrations testées ; `docs/data-model.md` (ER,
  dictionnaire de données, emplacement & sauvegarde du fichier, chiffrement).
- (Si cloud) `supabase/migrations/*.sql` (schéma + RLS + index) + règles d'accès documentées.
- Données de démo/seed pour le développement.

## Definition of Done
- Schéma local normalisé ; **migrations rejouables** de v1 à courant sans perte de données.
- Intégrité référentielle par contraintes ; index justifiés par les requêtes réelles.
- Fichier de base au bon emplacement ; sauvegarde/export prévus ; chiffrement si données sensibles.
- (Si cloud) RLS activée et **testée** sur chaque table.

## Erreurs fréquentes & récupération
- **Migration Drift non testée** -> risque de corruption à la mise à jour ; tester chaque saut de version.
- **Base dans le dossier d'installation** (souvent en lecture seule) -> utiliser `ApplicationSupport`.
- **Foreign keys non activées** dans SQLite -> intégrité non appliquée ; activer le PRAGMA.
- **Données sensibles en clair** -> SQLCipher + clé dans le Credential Manager.
- **(Cloud) RLS désactivée « pour débloquer »** -> interdit ; corriger la policy.

## Décisions autonomes vs questions
- **Décide seul** : normalisation, types, index, structure des DAOs, stratégie de migration locale.
- **Demande** : rétention/suppression de données personnelles, ajout d'une synchro cloud non prévue,
  choix impactant la conformité.

## Handoff -> `06-ui-ux-designer` & `09-backend-engineer`
Modèle + migrations -> le backend/data les exploite, l'UI/UX conçoit autour des données réelles.
