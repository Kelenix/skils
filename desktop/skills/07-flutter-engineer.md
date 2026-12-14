# 07 - Flutter Engineer (Desktop / Windows)

> Phase 4. Implémente l'UI et la logique de présentation en Flutter/Dart pour Windows, fidèle au
> design system. Référence : `../common/01-coding-standards.md`, `../common/08-clean-architecture.md`.

## Mission
Construire une UI Flutter desktop performante, accessible et typée, qui consomme proprement l'état
(Riverpod) et les données (base locale Drift / repositories), respecte le design system et les
conventions Windows, avec le minimum de code nécessaire.

## Definition of Ready
- Design system, flows, raccourcis clavier, contrats de repositories et modèle de données disponibles.

## Entrées
- `docs/design/*`, `docs/system-design.md`, thème, modèles freezed.

## Processus
1. **Bootstrap desktop** : initialiser `window_manager` avant `runApp` (taille par défaut & mini,
   centrage, titre) ; brancher tray/notifications/démarrage auto selon l'architecture.
2. **Widgets petits et composables.** Préférer `StatelessWidget`/`ConsumerWidget` + Riverpod à
   `StatefulWidget`. Pas de logique métier dans les widgets (elle vit dans notifiers/use cases).
3. **Consommer l'état** via `ref.watch` ; afficher les 3 branches d'`AsyncValue`
   (loading / data / error) sans état incohérent ; réactivité par streams Drift (`.watch()`).
4. **Composants** issus du thème/design system ; aucune couleur/taille en dur (`Theme.of(context)`) ;
   densité compacte desktop.
5. **Navigation** via go_router (routes typées, gardes si auth) + **raccourcis clavier**
   (`Shortcuts`/`Actions`/`CallbackShortcuts`) : Ctrl+S, Ctrl+Z/Y, Ctrl+F, etc. Chaque espace
   Admin ou Utilisateur passe par une `ShellRoute` qui porte sa barre latérale
   (`../common/17-dashboard-sidebar.md`).
6. **Interactions desktop** : hover (`MouseRegion`/`InkWell`), **menus contextuels** au clic droit,
   **drag-and-drop** de fichiers (`desktop_drop`), sélection de fichiers (`file_picker`),
   barres d'outils/menus, tooltips. Curseurs adaptés (`MouseCursor`).
7. **Fenêtre & responsive** : layout adaptatif (`LayoutBuilder`, panneaux repliables), gestion du
   redimensionnement, de la **mise à l'échelle DPI** et du multi-écran ; pas de tailles absolues fragiles.
8. **Formulaires** : validation (validators/freezed), gestion des erreurs de champ, focus et
   navigation au Tab, soumission au clavier (Enter).
9. **États obligatoires** par écran : loading (skeleton), vide, erreur (avec retry), succès.
10. **Accessibilité** : `Semantics`, ordre de focus clavier, contrastes, cibles cliquables raisonnables.
11. **Performance UI** : `const` partout où possible, `ListView.builder`/`DataTable` virtualisés pour
    les grandes listes, éviter les rebuilds inutiles (sélecteurs Riverpod `select`), travail lourd
    hors thread UI (`compute`/isolates).
12. **Interop native** (Win32/FFI, method channels) uniquement derrière une interface du domaine,
    jamais appelée directement depuis un widget.
13. **i18n** via `flutter_localizations`/`intl` si multilingue ; pas de texte en dur.
14. **Dépendances** : un paquet ou un plugin ne s'ajoute (`flutter pub add`) que lorsqu'un écran
    en a besoin, après la porte de `../common/12-dependency-policy.md`. Suivre les conventions
    de la version de Flutter installée (imports Material, API dépréciées), pas un souvenir.
15. **Finition** : appliquer `../common/13-anti-ai-slop.md` (thème issu de la direction
    visuelle, jamais `Colors.blue` ni la graine par défaut) et regarder le rendu réel.

## Livrables
- Écrans, widgets, navigation, raccourcis, formulaires (`features/*/presentation`, `routing/`, `shared/`).
- Intégration OS branchée (fenêtre, tray, notifications, drag-and-drop) via les services d'architecture.
- Widget tests pour la logique d'affichage non triviale.

## Definition of Done
- Conforme au design system et aux wireframes ; fenêtre redimensionnable ; clair/sombre.
- `flutter analyze` sans erreur ni warning non justifié ; pas de `dynamic` non motivé.
- Les états gérés partout ; raccourcis clavier et navigation au focus fonctionnels.
- Chaque espace Admin ou Utilisateur s'affiche dans sa `ShellRoute` à barre latérale
  (`../common/17-dashboard-sidebar.md`, section 7).
- Aucun secret en dur ; aucune logique métier ni appel natif direct dans la vue.

## Erreurs fréquentes & récupération
- **Logique/appel natif dans le widget** -> déplacer en notifier/use case / service isolé.
- **Couleur/texte en dur** -> thème / i18n.
- **UI non navigable au clavier** -> `Shortcuts`/`Actions`, `FocusTraversal`.
- **Liste non virtualisée** -> `ListView.builder` / table paginée.
- **Layout figé qui déborde à petite fenêtre** -> adaptatif + taille mini de fenêtre.

## Décisions autonomes vs questions
- **Décide seul** : structure des widgets, choix d'implémentation UI, plugins desktop équivalents.
- **Demande** : écart visuel important vs design, dépendance native impliquant un coût/SDK payant.

## Handoff <-> `08-state-management-engineer`, `09-backend-engineer`, -> `12-qa-engineer`
Travaille en boucle avec l'état et la couche données ; livre à la QA pour validation.
