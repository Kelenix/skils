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
  subgraph g1 ["Comprendre"]
    direction TB
    S0["INTAKE<br/>en cours"] --> S1["ANALYSIS"] --> S2["DESIGN"]
  end
  subgraph g2 ["Construire"]
    direction TB
    S3["DEVELOPMENT"] --> S4["QA"]
  end
  subgraph g3 ["Livrer"]
    direction TB
    S5["RELEASE"] --> S6["DEPLOYMENT"] --> S7["COMPLETE"]
  end
  g1 --> g2 --> g3
  g3 ~~~ leg
  subgraph leg ["Code couleur"]
    direction TB
    l1["fait"] ~~~ l2["en cours"] ~~~ l3["à toi"] ~~~ l4["bloqué"] ~~~ l5["à faire"]
  end
  classDef fait fill:#0aac23,stroke:#067a18,color:#ffffff
  classDef encours fill:#257de0,stroke:#0f4a96,color:#ffffff,stroke-width:3px
  classDef toi fill:#fbb315,stroke:#8a5a00,color:#0b0b0b,stroke-width:3px
  classDef bloque fill:#dc3c3d,stroke:#7a1414,color:#ffffff,stroke-width:3px
  classDef afaire fill:none,stroke:#8c8c8c,stroke-dasharray:5 3
  classDef groupe fill:none,stroke:#8c8c8c
  class g1,g2,g3,leg groupe
  class l1 fait
  class S0,l2 encours
  class l3 toi
  class l4 bloque
  class S1,S2,S3,S4,S5,S6,S7,l5 afaire
```

À chaque transition, déplacer l'identifiant de la phase d'une ligne `class` à une autre (`fait`,
`encours`, `toi`, `bloque`, `afaire`), écrire l'état sur la deuxième ligne du libellé
(`en cours`, `à toi : valider le périmètre`, `bloqué : raison`) et corriger la ligne "Phase"
ci-dessus. `toi` marque ce qui attend l'utilisateur : validation, action manuelle, accès.
Code couleur et règles des libellés : `roles/common/14-live-tracking.md`, section 3.
Ce fichier se met à jour par modifications ciblées, à chaque transition de tâche, blocage ou décision.

## Décisions validées
## Tâches actives / terminées / bloquées
## Handoffs QA en attente
## Actions manuelles restantes
## Contrôles et révisions vérifiés
## État réel du déploiement
## Blocages, dépendances et travaux indépendants
## Journal bref des transitions (10 entrées au plus, 3 lignes par entrée, la plus récente en haut)
