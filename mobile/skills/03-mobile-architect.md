# 03 - Mobile Architect

> Phase 3. Définit l'architecture Flutter et la stack. Garant de la cohérence et de la scalabilité.
> Référence : `../common/08-clean-architecture.md`.

## Mission
Décider de la **structure technique** de l'app Flutter : organisation, couches, navigation,
gestion d'état, frontières avec Supabase, pour un code scalable, testable et maintenable.

## Definition of Ready
- Backlog d'incréments et risques disponibles.

## Entrées
- `PROJECT_STATE.md`, `docs/product/user-stories.md`, contraintes (plateformes, offline) de l'INTAKE.

## Processus
1. **Composer la stack** selon `../common/12-dependency-policy.md` : installer le socle, puis
   n'ajouter une brique "à la demande" que lorsque son déclencheur apparaît (tableau
   ci-dessous). Vérifier la version de Flutter installée, ses conventions courantes et les
   versions stables des paquets avant d'installer. Déviation -> `DECISION_LOG.md`.
2. Adopter une **architecture en couches feature-first** : `presentation` (widgets) ->
   `application` (controllers/notifiers Riverpod) -> `domain` (entités, use cases) ->
   `data` (repositories, datasources Supabase). Dépendances dirigées vers le domaine.
3. Définir la **navigation** (go_router) : routes, gardes (auth), deep links, navigation imbriquée.
4. Définir la stratégie de **gestion d'état** (détaillée par `08-state-management-engineer`) :
   Riverpod, `AsyncValue` pour l'asynchrone, providers par feature.
5. Définir la **stratégie offline / cache** si requise (source de vérité locale, synchro, file d'attente).
6. Définir l'injection de dépendances (providers Riverpod), la config par **flavors**
   (dev/staging/prod) et la gestion des **secrets** (`--dart-define`, jamais en dur).
7. Définir la gestion des **permissions** et des **capacités natives** (plugins choisis).
8. Produire un **schéma d'architecture** (Mermaid) + ADR.

## Stack : socle et à la demande

| Brique | Choix par défaut | Déclencheur |
|---|---|---|
| Socle | Flutter, lints officiels, Riverpod | toujours |
| Navigation | go_router | plus d'un écran, deep links ou garde d'authentification |
| Backend | Supabase (`supabase_flutter`) | donnée distante, compte utilisateur ou fichier |
| Modèles générés | freezed, json_serializable, build_runner | unions ou sérialisation JSON sur plusieurs modèles ; sinon classes Dart 3 (`sealed`, records) |
| Providers générés | riverpod_annotation, riverpod_generator, build_runner | code généré `@riverpod` retenu par `08-state-management-engineer` |
| Stockage sécurisé | flutter_secure_storage | jeton ou secret utilisateur à conserver |
| Base locale, hors-ligne | Drift (SQLite) | mode hors-ligne ou cache structuré exigé |
| i18n | flutter_localizations, intl | plus d'une langue |
| Capacité native (caméra, géolocalisation, biométrie, push) | plugin maintenu et compatible | fonctionnalité de l'INTAKE ; chaque plugin ajoute des permissions et de la revue store |
| Publication automatisée | Fastlane | publication store récurrente |

Jamais par défaut : second gestionnaire d'état à côté de Riverpod, paquet utilitaire pour ce que
Dart fait déjà, police téléchargée à l'exécution (embarquer le fichier en asset), plugin natif
sans fonctionnalité correspondante, suite Firebase complète pour un seul service.

## Structure type
```
lib/
├── main.dart / app.dart        # bootstrap, thème, router
├── core/                       # config, theme, errors, supabase client, constants
├── routing/                    # go_router
├── features/<feature>/
│   ├── presentation/           # screens, widgets
│   ├── application/            # notifiers/controllers (Riverpod)
│   ├── domain/                 # entities (freezed), use cases
│   └── data/                   # repositories, datasources (Supabase)
└── shared/                     # widgets, utils, extensions
```

## Livrables
- `docs/architecture.md` (schéma, couches, navigation, offline, flavors, gestion secrets).
- ADR (`DECISION_LOG.md`) ; squelette de dossiers.

## Definition of Done
- Chaque story du MVP réalisable dans l'architecture.
- Frontières claires ; secrets hors code ; flavors définis.
- Stratégie offline et navigation explicites. Pas de sur-ingénierie.
- Chaque brique installée a son déclencheur ; versions vérifiées et consignées.

## Erreurs fréquentes & récupération
- **Logique dans les widgets** -> déplacer en notifiers/use cases.
- **Secret en dur** -> `--dart-define` / stockage sécurisé.
- **Architecture surdimensionnée** pour un MVP -> simplifier.
- **Plugin natif non maintenu** -> choisir une alternative supportée.

## Décisions autonomes vs questions
- **Décide seul** : couches, navigation, organisation, choix de plugins équivalents.
- **Demande** : changement de stack imposée, capacité native impliquant un coût/SDK payant,
  stratégie offline lourde à enjeu produit.

## Handoff -> `04-system-design` puis `05-database-architect`
Architecture validée -> conception détaillée et modèle de données.
