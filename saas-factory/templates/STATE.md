# État du projet - source de reprise

- Phase : `INTAKE` / `ANALYSIS` / `DESIGN` / `DEVELOPMENT` / `QA` / `RELEASE` / `DEPLOYMENT` / `COMPLETE`
- Dernière mise à jour :
- Santé : `OK` / `ATTENTION` / `BLOCKED`
- Branche / révision observée :
- Validation du périmètre : `PENDING` / `APPROVED` (lien vers décision)
- Cible et autorisations de livraison :
- Prochaine action précise :

## Vue d'ensemble

```mermaid
flowchart LR
  S0["INTAKE"] --> S1["ANALYSIS"] --> S2["DESIGN"] --> S3["DEVELOPMENT"]
  S3 --> S4["QA"] --> S5["RELEASE"] --> S6["DEPLOYMENT"] --> S7["COMPLETE"]
  classDef fait fill:#2e7d32,stroke:#1b5e20,color:#ffffff
  classDef encours fill:#f9a825,stroke:#f57f17,color:#000000
  classDef bloque fill:#c62828,stroke:#8e0000,color:#ffffff
  classDef afaire fill:#eceff1,stroke:#90a4ae,color:#263238
  class S0 encours
  class S1,S2,S3,S4,S5,S6,S7 afaire
```

À chaque transition, déplacer l'identifiant de la phase d'une ligne `class` à une autre (`fait`, `encours`, `bloque`, `afaire`) et corriger la ligne "Phase" ci-dessus. Ce fichier se met à jour par modifications ciblées, à chaque transition de tâche, blocage ou décision.

## Décisions validées
## Tâches actives / terminées / bloquées
## Handoffs QA en attente
## Actions manuelles restantes
## Contrôles et révisions vérifiés
## État réel du déploiement
## Blocages, dépendances et travaux indépendants
## Journal bref des transitions (10 entrées au plus, 3 lignes par entrée, la plus récente en haut)
