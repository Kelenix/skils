# 04 - System Design

> Phase 3. Conception détaillée : modules, contrats repositories, flux, synchronisation. Le « comment ».

## Mission
Détailler le fonctionnement interne du logiciel : contrats des repositories, flux de données entre
couches, gestion de l'asynchrone et du local-first, stratégies de cache/synchro et de résilience.

## Definition of Ready
- Architecture desktop validée (`docs/architecture.md`).

## Entrées
- `docs/architecture.md`, user stories, modèle de données préliminaire.

## Processus
1. Définir les **contrats des repositories** (interfaces du domaine) : signatures, entrées/sorties
   typées (freezed), erreurs possibles (`Failure` typés). Le domaine ne connaît pas la source de
   données (base locale Drift/SQLite, API ou Supabase). Ceux du premier jalon ; les suivants se
   figent dans le lot de contrat de leur incrément (`../common/16-work-breakdown.md`, section 4).
2. Modéliser les **flux** des parcours critiques (Mermaid sequence) : ouverture/lecture, mutation,
   traitement long (isolate), et synchro cloud si requise.
3. Définir la gestion de l'**asynchrone** : `AsyncValue` (loading/data/error) partout, pas d'état
   incohérent ; annulation et `dispose` des abonnements/streams (watch Drift).
4. Définir la **stratégie local-first / cache** : la base locale (Drift/SQLite) est la source de
   vérité ; si synchro cloud requise -> politique de synchro, résolution de conflits, file
   d'opérations en attente pour le mode hors-ligne.
5. Définir **pagination**, tri, filtrage standardisés ; **streams réactifs** (Drift `watch`) ou
   realtime cloud si pertinent.
6. Définir la **résilience** : timeouts, retries (transitoire only), idempotence des mutations.

## Livrables
- `docs/system-design.md` : contrats repositories, diagrammes de séquence, stratégie local-first / synchro.
- Interfaces de domaine esquissées + modèles freezed.

## Definition of Done
- Chaque parcours critique a un flux documenté de bout en bout (local, et synchro cloud si requise).
- Contrats typés avec erreurs définies ; états asynchrones modélisés.
- Stratégie de cache/synchro explicite et cohérente.

## Erreurs fréquentes & récupération
- **Domaine couplé à la source de données** -> introduire une interface de repository.
- **États asynchrones non gérés** (pas de loading/error) -> utiliser `AsyncValue`.
- **Stream/abonnement non libéré** -> fuite ; `dispose`/`autoDispose`.
- **Conflit de synchro non géré** -> définir la règle (dernier gagne / fusion).

## Décisions autonomes vs questions
- **Décide seul** : forme des contrats, cache, pagination, schéma de la base locale.
- **Demande** : stratégie de synchro cloud complexe à enjeu produit, choix d'un service de sync payant.

## Handoff -> `05-database-architect`
Contrats et flux -> modèle de données et policies qui les soutiennent.
