# État du projet - PROJECT_STATE

> Tableau de bord tenu par Claude **à chaque événement** (lot démarré, confié, terminé, blocage,
> décision), pas seulement en fin de phase. Il montre où en est le projet et permet de
> **reprendre** le travail dans une nouvelle session. Toujours lire ce fichier avant d'agir.
> Règles de tenue : `.claude/skills/common/14-live-tracking.md`.

## Snapshot

- **Profil** : EXPRESS / STANDARD / COMPLET
- **Phase courante** : 0 - Cadrage
- **Avancement** : 0 lot sur 0 (0 %)
- **Dernière mise à jour** : <date>
- **Santé** : OK / attention / bloqué
- **Prochaine action** :

## Vue d'ensemble

```mermaid
flowchart LR
  P0["0 Cadrage"] --> P1["1 Produit"] --> P2["2 Plan"] --> P3["3 Architecture"] --> P4["4 Implémentation"]
  P4 --> P5["5 Qualité et performance"] --> P6["6 Distribution"] --> P7["7 Documentation"] --> P8["8 Maintenance"]
  classDef fait fill:#2e7d32,stroke:#1b5e20,color:#ffffff
  classDef encours fill:#f9a825,stroke:#f57f17,color:#000000
  classDef bloque fill:#c62828,stroke:#8e0000,color:#ffffff
  classDef afaire fill:#eceff1,stroke:#90a4ae,color:#263238
  class P0 encours
  class P1,P2,P3,P4,P5,P6,P7,P8 afaire
```

> Changer un état : déplacer l'identifiant de la phase d'une ligne `class` à une autre (`fait`,
> `encours`, `bloque`, `afaire`). Le tableau ci-dessous dit la même chose en toutes lettres.

## Avancement par phase

| Phase | État | Notes |
|-------|------|-------|
| 0 - Cadrage & intake        | à faire | |
| 1 - Définition produit      | à faire | |
| 2 - Planification           | à faire | |
| 3 - Architecture & design   | à faire | |
| 4 - Implémentation          | à faire | |
| 5 - Qualité & performance   | à faire | |
| 6 - Distribution            | à faire | |
| 7 - Documentation           | à faire | |
| 8 - Maintenance             | à faire | |

> États : à faire, en cours, fait, en attente (raison)

## Backlog incréments (incrément vertical = livrable)

| ID | Incrément | Exigence liée | Priorité | État | Preuve |
|----|-----------|---------------|----------|------|--------|
| | | | | | |

## Lots en cours

| Lot | Confié à | Modèle | État |
|-----|----------|--------|------|
| | | | |

> "Confié à" : session principale, ou le sous-agent (`eclaireur`, `executant`, `verificateur`,
> `expert`). Un lot terminé quitte ce tableau ; son état et sa preuve vont dans le backlog.

## Décisions ouvertes / questions à l'utilisateur

- [ ] (aucune pour l'instant)

## Blocages

- (aucun)

## Tâches manuelles utilisateur en attente

- voir `docs/manual-tasks.md` (certificat de signature, compte Partner Center, clés API)

## Journal (10 entrées au plus, 3 lignes par entrée, la plus récente en haut)

- <date> : Initialisation du projet. Suite : cadrage.
