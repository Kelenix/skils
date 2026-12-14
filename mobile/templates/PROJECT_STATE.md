# État du projet - NOM-DU-PROJET

> Tableau de bord tenu par Claude à chaque événement (lot démarré, confié, terminé, blocage,
> décision), pas seulement en fin de phase. Il montre où en est le projet et permet de reprendre
> le travail dans une nouvelle session. Toujours lire ce fichier avant d'agir.
> Règles de tenue et code couleur : `.claude/skills/common/14-live-tracking.md`.

## En un coup d'oeil

```mermaid
flowchart TB
  t1["Phase<br/>0 Cadrage<br/>en cours"]
  t2["Incréments faits<br/>définis en phase 2"]
  t3["Santé<br/>bonne"]
  t4["Blocages<br/>aucun"]
  t5["À toi<br/>rien pour l'instant"]
  t3 ~~~ leg
  subgraph leg ["Code couleur"]
    direction LR
    l1["fait"] ~~~ l2["en cours"] ~~~ l3["à toi"] ~~~ l4["bloqué"] ~~~ l5["à faire"]
  end
  classDef fait fill:#0aac23,stroke:#067a18,color:#ffffff
  classDef encours fill:#257de0,stroke:#0f4a96,color:#ffffff,stroke-width:3px
  classDef toi fill:#fbb315,stroke:#8a5a00,color:#0b0b0b,stroke-width:3px
  classDef bloque fill:#dc3c3d,stroke:#7a1414,color:#ffffff,stroke-width:3px
  classDef afaire fill:none,stroke:#8c8c8c,stroke-dasharray:5 3
  classDef groupe fill:none,stroke:#8c8c8c
  class leg groupe
  class t3,t4,t5,l1 fait
  class t1,l2 encours
  class l3 toi
  class l4 bloque
  class t2,l5 afaire
```

- **Prochaine action** : cadrage : lire `INTAKE.md`, reformuler le besoin, poser les vraies
  questions en une fois.
- **Profil** : choisi au cadrage (EXPRESS, STANDARD ou COMPLET)
- **Mise à jour** : AAAA-MM-JJ

## Phases

```mermaid
flowchart LR
  subgraph g1 ["Préparer"]
    direction TB
    P0["0 Cadrage<br/>en cours"] --> P1["1 Produit"] --> P2["2 Plan"]
  end
  subgraph g2 ["Construire"]
    direction TB
    P3["3 Architecture"] --> P4["4 Implémentation"] --> P5["5 Qualité<br/>et performance"]
  end
  subgraph g3 ["Livrer"]
    direction TB
    P6["6 Publication<br/>stores"] --> P7["7 Documentation"] --> P8["8 Maintenance"]
  end
  g1 --> g2 --> g3
  classDef fait fill:#0aac23,stroke:#067a18,color:#ffffff
  classDef encours fill:#257de0,stroke:#0f4a96,color:#ffffff,stroke-width:3px
  classDef toi fill:#fbb315,stroke:#8a5a00,color:#0b0b0b,stroke-width:3px
  classDef bloque fill:#dc3c3d,stroke:#7a1414,color:#ffffff,stroke-width:3px
  classDef afaire fill:none,stroke:#8c8c8c,stroke-dasharray:5 3
  classDef groupe fill:none,stroke:#8c8c8c
  class g1,g2,g3 groupe
  class P0 encours
  class P1,P2,P3,P4,P5,P6,P7,P8 afaire
```

## Incréments

```mermaid
flowchart TB
  %% Une colonne par groupe de priorité, dans l'ordre d'exécution, par exemple :
  %% c1["MVP : 1 sur 3"] ~~~ I1["Inc-1 Nom court<br/>fait : a1b2c3d"] --> I2["Inc-2 Nom court<br/>en cours : 2 lots"] --> I3["Inc-3 Nom court"]
  c1["Backlog"] ~~~ I0["défini en phase 2<br/>une colonne par groupe"]
  classDef fait fill:#0aac23,stroke:#067a18,color:#ffffff
  classDef encours fill:#257de0,stroke:#0f4a96,color:#ffffff,stroke-width:3px
  classDef toi fill:#fbb315,stroke:#8a5a00,color:#0b0b0b,stroke-width:3px
  classDef bloque fill:#dc3c3d,stroke:#7a1414,color:#ffffff,stroke-width:3px
  classDef afaire fill:none,stroke:#8c8c8c,stroke-dasharray:5 3
  classDef titre fill:none,stroke:none,font-weight:bold
  class c1 titre
  class I0 afaire
```

## En cours : qui fait quoi

```mermaid
flowchart LR
  h1(["Phase 0 Cadrage"]) --> L1["Cadrage et plan<br/>session principale"]
  classDef fait fill:#0aac23,stroke:#067a18,color:#ffffff
  classDef encours fill:#257de0,stroke:#0f4a96,color:#ffffff,stroke-width:3px
  classDef toi fill:#fbb315,stroke:#8a5a00,color:#0b0b0b,stroke-width:3px
  classDef bloque fill:#dc3c3d,stroke:#7a1414,color:#ffffff,stroke-width:3px
  classDef afaire fill:none,stroke:#8c8c8c,stroke-dasharray:5 3
  class h1,L1 encours
```

## À toi : décisions, blocages, PR à fusionner, tâches manuelles

```mermaid
flowchart TB
  c1["Décisions à prendre"] ~~~ d1["aucune pour l'instant"]
  c2["Blocages"] ~~~ b1["aucun"]
  c3["PR à fusionner"] ~~~ p1["aucune pour l'instant"]
  c4["Tâches manuelles"] ~~~ m1["aucune pour l'instant"]
  classDef fait fill:#0aac23,stroke:#067a18,color:#ffffff
  classDef encours fill:#257de0,stroke:#0f4a96,color:#ffffff,stroke-width:3px
  classDef toi fill:#fbb315,stroke:#8a5a00,color:#0b0b0b,stroke-width:3px
  classDef bloque fill:#dc3c3d,stroke:#7a1414,color:#ffffff,stroke-width:3px
  classDef afaire fill:none,stroke:#8c8c8c,stroke-dasharray:5 3
  classDef titre fill:none,stroke:none,font-weight:bold
  class c1,c2,c3,c4 titre
  class d1,b1,p1,m1 fait
```

## Journal (10 entrées au plus, 3 lignes par entrée, la plus récente en haut)

- AAAA-MM-JJ : Initialisation du projet. Suite : cadrage.
