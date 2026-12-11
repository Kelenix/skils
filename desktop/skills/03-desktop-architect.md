# 03 - Desktop Architect (Windows / Flutter)

> Phase 3. Définit l'architecture Flutter desktop et la stack. Garant de la cohérence, de la
> scalabilité et de la bonne intégration à Windows. Référence : `../common/08-clean-architecture.md`.

## Mission
Décider de la **structure technique** du logiciel Flutter Windows : organisation, couches,
navigation, gestion d'état, persistance locale, intégration OS et frontières avec le natif,
pour un code scalable, testable et maintenable.

## Definition of Ready
- Backlog d'incréments et risques disponibles.

## Entrées
- `PROJECT_STATE.md`, `docs/product/user-stories.md`, contraintes (versions Windows, local-first
  vs cloud, intégrations OS et natives) de l'INTAKE.

## Processus
1. **Composer la stack** selon `../common/12-dependency-policy.md` : installer le socle, puis
   n'ajouter une brique "à la demande" que lorsque son déclencheur apparaît (tableau
   ci-dessous). Vérifier la version de Flutter installée, ses conventions courantes et les
   versions stables des paquets avant d'installer. Déviation -> `DECISION_LOG.md`.
2. Adopter une **architecture en couches feature-first** : `presentation` (widgets) ->
   `application` (controllers/notifiers Riverpod) -> `domain` (entités, use cases) ->
   `data` (repositories, datasources : base locale Drift, fichiers, API/Supabase). Dépendances
   dirigées vers le domaine.
3. Définir la **navigation** (go_router) : routes, gardes (auth si requise), navigation imbriquée,
   et **raccourcis clavier** globaux/écran (Shortcuts/Actions).
4. Définir la stratégie de **gestion d'état** (détaillée par `08-state-management-engineer`) :
   Riverpod, `AsyncValue` pour l'asynchrone, streams Drift `watch` pour la réactivité.
5. Définir la **persistance locale** (source de vérité) : base Drift/SQLite, fichiers de config
   (`ApplicationSupport`), et, si requis, **synchro cloud** (file d'opérations, mode hors-ligne).
6. Définir l'**intégration OS Windows** : gestion de la **fenêtre** (window_manager : taille min,
   position, plein écran, fermeture vers le tray), **system tray** (tray_manager), **notifications
   natives** (local_notifier), **démarrage automatique** (launch_at_startup), **fichiers &
   drag-and-drop** (file_picker, desktop_drop), **single-instance** si nécessaire, associations de
   fichiers / protocole custom, **menus** et menus contextuels (clic droit).
7. Définir l'**interop native** quand une API Windows manque en Dart : **FFI** (`dart:ffi`) +
   package **win32**, ou **method channel** vers du C++ (`windows/runner`). Isoler derrière une
   interface du domaine.
8. Définir l'injection de dépendances (providers Riverpod), la config par **flavors/environnements**
   (dev/prod) et la gestion des **secrets** (`--dart-define`, jamais en dur ; secrets utilisateur
   dans le Credential Manager).
9. Définir la stratégie de **mise à jour** (auto_updater/WinSparkle ou Microsoft Store) et de
   **packaging** (MSIX / installeur), cadrage avec `13-windows-distribution-engineer`.
10. Produire un **schéma d'architecture** (Mermaid) + ADR.

## Stack : socle et à la demande

| Brique | Choix par défaut | Déclencheur |
|---|---|---|
| Socle | Flutter (Windows), lints officiels, Riverpod | toujours |
| Navigation | go_router | plusieurs écrans ou routes imbriquées |
| Persistance locale | Drift (SQLite) | première donnée à conserver |
| Modèles générés | freezed, build_runner | unions ou sérialisation sur plusieurs modèles ; sinon classes Dart 3 (`sealed`, records) |
| Providers générés | riverpod_annotation, riverpod_generator, build_runner | code généré `@riverpod` retenu par `08-state-management-engineer` |
| Fenêtre | window_manager | taille minimale, position mémorisée, barre de titre personnalisée ou fermeture vers la zone de notification |
| Zone de notification | tray_manager | icône permanente exigée |
| Notifications natives | local_notifier | notification système exigée |
| Démarrage automatique | launch_at_startup | exigence explicite de l'INTAKE |
| Fichiers | file_picker, desktop_drop | import, export ou glisser-déposer |
| Interop native | `dart:ffi`, win32 | API Windows absente de Dart |
| Synchro cloud | Supabase ou API | synchronisation ou compte exigés |
| Stockage sécurisé | flutter_secure_storage | jeton ou secret utilisateur à conserver |
| Mise à jour automatique | auto_updater ou Microsoft Store | distribution avec mises à jour |
| Packaging | MSIX ou installeur signé | préparation de la release |

Jamais par défaut : plugin d'intégration OS sans fonctionnalité correspondante, second
gestionnaire d'état à côté de Riverpod, paquet utilitaire pour ce que Dart fait déjà, police
téléchargée à l'exécution (embarquer le fichier en asset).

## Structure type
```
lib/
├── main.dart / app.dart        # bootstrap, init window_manager, thème, router
├── core/                       # config, theme, errors, constants, window/tray/notifications
├── routing/                    # go_router + raccourcis clavier
├── features/<feature>/
│   ├── presentation/           # screens, widgets desktop (menus, panneaux, dialogs)
│   ├── application/            # notifiers/controllers (Riverpod)
│   ├── domain/                 # entities (freezed), use cases
│   └── data/                   # repositories, datasources (Drift, fichiers, API)
├── data/local/                 # base Drift (tables, DAOs, migrations)
└── shared/                     # widgets, utils, extensions
windows/                        # runner C++ (interop native, config MSIX)
```

## Livrables
- `docs/architecture.md` (schéma, couches, navigation, persistance locale, intégration OS,
  interop native, flavors, gestion secrets, stratégie de mise à jour).
- ADR (`DECISION_LOG.md`) ; squelette de dossiers.

## Definition of Done
- Chaque story du MVP réalisable dans l'architecture.
- Frontières claires ; secrets hors code ; environnements définis.
- Persistance locale, intégration OS et stratégie de mise à jour explicites. Pas de sur-ingénierie.
- Chaque brique installée a son déclencheur ; versions vérifiées et consignées.

## Erreurs fréquentes & récupération
- **Logique dans les widgets** -> déplacer en notifiers/use cases.
- **Secret en dur** -> `--dart-define` / Credential Manager.
- **Appel Win32/FFI dispersé dans l'UI** -> isoler derrière une interface du domaine.
- **Architecture surdimensionnée** pour un MVP -> simplifier.
- **Plugin desktop non maintenu / sans support Windows** -> choisir une alternative supportée.

## Décisions autonomes vs questions
- **Décide seul** : couches, navigation, organisation, choix de plugins équivalents, interop.
- **Demande** : changement de stack imposée, dépendance native impliquant un coût/SDK payant,
  ajout d'une synchro cloud ou d'un canal de mise à jour à enjeu produit/financier.

## Handoff -> `04-system-design` puis `05-database-architect`
Architecture validée -> conception détaillée et modèle de données.
