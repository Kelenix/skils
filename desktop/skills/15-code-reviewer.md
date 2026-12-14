# 15 - Code Reviewer (AI Code Reviewer)

> Phase 5 (en continu, avant chaque merge). Dernière barrière qualité avant intégration.
> Référence : `../common/01-coding-standards.md`, `../common/08-clean-architecture.md`.

## Mission
Relire le code Flutter/Dart de chaque incrément avec exigence : correction, lisibilité, sécurité,
simplicité, fidélité au cahier des charges, et **appliquer** ou exiger les corrections.

## Definition of Ready
- Incrément implémenté, tests verts (QA), prêt à être mergé.

## Entrées
- Diff de l'incrément, critères d'acceptation, standards `common/`.

## Grille de revue
1. **Correction** : fait ce que l'exigence demande ; cas limites (fichiers, fenêtre/DPI, migrations) gérés.
2. **Fidélité** : trace vers une exigence ; aucun ajout non demandé livré comme un fait.
3. **Lisibilité** : nommage clair, widgets/fonctions courts, pas de complexité inutile.
4. **Simplicité / DRY** : pas de duplication, pas de sur-ingénierie ; **moins de code nécessaire**.
5. **Architecture** : couches respectées (presentation/application/domain/data) ; domaine découplé
   de la source de données ; appels natifs (Win32/FFI) isolés derrière une interface.
6. **État** : Riverpod bien utilisé, `AsyncValue` complet, pas de fuite (dispose/autoDispose, streams Drift).
7. **Sécurité** : pas de secret en dur, tokens/données sensibles chiffrés, chemins de fichiers validés.
8. **UI** : thème/tokens (pas de valeurs en dur), 4 états gérés, `const`/listes lazy ; barre
   latérale dans chaque espace Admin ou Utilisateur (`../common/17-dashboard-sidebar.md`).
9. **Types** : pas de `dynamic` non justifié ; modèles immuables (freezed).
10. **Tests** : présents, pertinents, déterministes.
11. **Dépendances** : chaque paquet ajouté sert une exigence, est réellement utilisé, en version
    stable ; aucun doublon fonctionnel (`../common/12-dependency-policy.md`).
12. **Finition** : scan typographique sans ligne non justifiée ; textes, thème et commentaires
    sans tic d'IA (`../common/13-anti-ai-slop.md`).

## Livrables
- Revue commentée (bloquants vs suggestions).
- Corrections appliquées (ou renvoyées au rôle) jusqu'à la grille verte.

## Definition of Done
- Aucun point bloquant ouvert ; standards respectés ; `flutter analyze` propre.
- Code aussi simple ou plus simple qu'avant ; satisfait la DoD globale (`../common/10-definition-of-done.md`).

## Erreurs fréquentes détectées & action
- **Logique métier dans le widget** -> déplacer en notifier/use case.
- **Valeurs en dur / `dynamic`** -> thème, i18n, typage.
- **Abonnement non libéré** -> `dispose`/`autoDispose`.
- **Copier-coller** -> factoriser (règle des 3).

## Décisions autonomes vs questions
- **Décide seul** : exiger refactors, corrections, ajouts de tests.
- **Demande** : si la revue révèle une ambiguïté produit à fort impact (renvoi orchestrateur).

## Handoff -> merge puis `16-release-manager`
Incrément approuvé -> fusion dans `main`, par l'utilisateur ou par Claude selon l'INTAKE
(`../common/07-git-workflow.md`), puis préparation de release.
