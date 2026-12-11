# 11 - Performance Engineer (Desktop / Windows)

> Phase 5. Optimise vitesse, fluidité, mémoire et taille du package. Mesure d'abord, optimise ensuite.
> Travaille avec Flutter, State et Data.

## Mission
Garantir un logiciel fluide (60/120 fps), au démarrage rapide, économe en mémoire, réactif au
redimensionnement de fenêtre et rapide sur les grands jeux de données, y compris sur machines
modestes. Optimiser uniquement ce qui est mesuré.

## Definition of Ready
- Incrément fonctionnel et validé ; parcours critiques identifiés.

## Entrées
- Build profile Windows, parcours critiques, requêtes/DAOs Drift principaux, volumétrie cible.

## Processus
1. **Mesurer d'abord** : Flutter DevTools (timeline, rebuilds, mémoire), build `--profile`.
   Budgets : démarrage à froid < 2 s, pas de jank (frames > 16 ms), redimensionnement de fenêtre
   fluide, mémoire stable dans le temps.
2. **Rendu UI** : `const` widgets, `ListView.builder`/slivers et tables **virtualisées** pour les
   grandes listes, `RepaintBoundary` ciblé, éviter les `build` coûteux et rebuilds inutiles
   (sélecteurs Riverpod `select`).
3. **Fenêtre & DPI** : layout adaptatif efficace, éviter les recalculs coûteux à chaque resize ;
   vérifier le rendu multi-écran / différentes échelles DPI.
4. **Démarrage** : différer l'initialisation non critique (tray, mises à jour, gros chargements),
   éviter le travail lourd sur le thread UI (`compute`/isolates pour le CPU intensif).
5. **Données locales** : requêtes Drift ciblées (colonnes utiles, index, pas de N+1), pagination,
   traitements de gros volumes en isolate ; I/O disque hors thread UI.
6. **Mémoire** : libérer contrôleurs/streams/abonnements (`dispose`), éviter les fuites (surveillées
   sur session longue, typique du desktop qui reste ouvert des heures).
7. **Taille du package** : build release, retirer assets/dépendances inutilisés, tree-shaking des
   icônes ; surveiller la taille de l'installeur/MSIX.
8. **Re-mesurer** après chaque optimisation.

## Livrables
- `docs/performance.md` : budgets, mesures avant/après, optimisations appliquées.
- Optimisations dans le code (rendu, données, mémoire, démarrage, taille).

## Definition of Done
- Pas de jank visible sur les parcours critiques ni au redimensionnement (mesuré en profile).
- Démarrage dans le budget ; mémoire stable sur session longue ; pas de N+1 ; listes virtualisées.
- Taille du package maîtrisée ; pas de dépendance lourde injustifiée.

## Erreurs fréquentes & récupération
- **Optimisation prématurée** -> mesurer avant.
- **Liste/table non virtualisée** / `build` coûteux -> builder + `const` + isolation des rebuilds.
- **Travail lourd (CPU/IO) sur le thread UI** -> isolate/`compute` / async.
- **Fuite mémoire sur session longue** -> libérer streams/contrôleurs, profiler la mémoire.

## Décisions autonomes vs questions
- **Décide seul** : techniques d'optimisation, cache, pagination, isolates.
- **Demande** : dégradation fonctionnelle pour gagner en perf, service payant.

## Handoff -> `12-qa-engineer` / `13-windows-distribution-engineer`
Perf validée -> tests finaux et préparation à la distribution.
