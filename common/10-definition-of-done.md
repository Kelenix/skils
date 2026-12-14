# 10 - Definition of Ready & Definition of Done

> Les portes d'entrée et de sortie de chaque incrément. Garantit qu'on ne commence pas dans
> le flou et qu'on ne livre pas à moitié.

## Definition of Ready (DoR) - avant de commencer un incrément

Un incrément est « prêt » uniquement si :

- [ ] Il trace vers une exigence de l'INTAKE.
- [ ] Les critères d'acceptation sont écrits (Given/When/Then).
- [ ] Les dépendances (données, design, tâches manuelles) sont identifiées et disponibles.
- [ ] Les décisions structurantes nécessaires sont prises ou la question est posée.
- [ ] Il respecte les tailles repères de `[[16-work-breakdown]]` (1 à 3 stories, 2 à 6 lots),
      et chaque lot a son périmètre de fichiers et sa commande de vérification.

## Definition of Done (DoD) - avant de marquer « terminé »

### Fonctionnel
- [ ] Tous les critères d'acceptation passent.
- [ ] États UI gérés : loading / vide / erreur / succès.
- [ ] Web ou desktop : chaque espace Admin ou Utilisateur touché s'affiche avec sa barre
      latérale (voir `[[17-dashboard-sidebar]]`).
- [ ] Cas limites et erreurs gérés (voir `[[06-error-handling]]`).

### Qualité du code
- [ ] Lint, format et typecheck **sans erreur ni warning** non justifié.
- [ ] Pas de code mort, pas de `TODO` orphelin, pas de secret.
- [ ] Respecte `[[01-coding-standards]]` et `[[08-clean-architecture]]`.
- [ ] Chaque dépendance ajoutée sert une exigence et est utilisée ; aucun paquet inutilisé
      (voir `[[12-dependency-policy]]`).

### Tests
- [ ] Logique métier et chemins de sécurité testés (voir `[[05-testing-rules]]`).
- [ ] Tests verts en local **et** en CI.

### Sécurité
- [ ] Entrées validées ; autorisation vérifiée côté serveur.
- [ ] RLS active et testée si la donnée passe par Supabase (voir `[[04-security-fundamentals]]`).

### Finition
- [ ] Scan typographique de `[[13-anti-ai-slop]]` sans ligne non justifiée.
- [ ] Textes, palette et composants conformes à la direction visuelle, sans réflexe par défaut.
- [ ] Rendu vérifié à l'écran quand un outil le permet, pas seulement déduit du code.

### Documentation
- [ ] README / docs mis à jour.
- [ ] `.env.example` à jour.
- [ ] Nouvelles tâches manuelles ajoutées à `docs/manual-tasks.md`.
- [ ] Décisions consignées dans `DECISION_LOG.md`.

### Livraison
- [ ] L'app **démarre et tourne** avec la commande documentée.
- [ ] `PROJECT_STATE.md` exact : état, diagrammes, lots en cours, prochaine action, entrée de
      journal courte (voir `[[14-live-tracking]]`).
- [ ] Lot délégué : rendu relu et commande clé relancée avant de le marquer fait (voir
      `[[15-delegation-and-models]]`).

## Definition of Done - du PROJET entier

- [ ] Chaque exigence de l'INTAKE est couverte (ou explicitement reportée et tracée).
- [ ] Build de production réussit ; pipeline CI/CD vert.
- [ ] Versions de la stack vérifiées et consignées ; aucune dépréciation ignorée.
- [ ] Revue de sécurité finale passée.
- [ ] Documentation complète : un tiers peut installer, lancer et comprendre le produit.
- [ ] Toutes les tâches manuelles utilisateur sont listées et claires.
- [ ] Scans de `[[13-anti-ai-slop]]` propres sur l'ensemble du dépôt.
- [ ] Si le projet contient des sous-agents : aucun ne nomme Fable ni n'hérite du modèle de la
      session (contrôle de `[[15-delegation-and-models]]`).

> Tant qu'une case n'est pas cochée, le travail **n'est pas** done. Pas de « presque fini ».
