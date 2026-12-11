# 14 - Suivi en direct et journaux courts

> Le suivi sert à deux choses : que l'utilisateur voie où en est le projet en ouvrant un seul
> fichier, et que le travail reprenne sans relire la conversation. Ce qui ne sert ni l'un ni
> l'autre n'y entre pas. Rôle pilote : `00-ai-project-director`.
> Référence : `[[02-project-management]]`, `[[03-documentation-rules]]`,
> `[[15-delegation-and-models]]`.

## 1. Mettre à jour à chaque événement

Le suivi se met à jour dans le tour où l'événement se produit, avant de passer à la suite.
Jamais en bloc à la fin d'une phase : entre deux mises à jour l'utilisateur ne voit rien, et
une session interrompue perd l'état.

| Événement | À mettre à jour tout de suite |
|---|---|
| Lot démarré | `PROJECT_STATE.md` : le lot entre dans "Lots en cours", diagramme |
| Lot confié à un sous-agent, puis rendu | `PROJECT_STATE.md` : colonnes "Confié à", "Modèle" et "État" du lot |
| Lot terminé et vérifié | `PROJECT_STATE.md` : état et preuve dans le backlog, avancement, diagramme, prochaine action ; `CHANGELOG.md` si le changement se voit ; docs concernées |
| Décision structurante | `DECISION_LOG.md` : une entrée ; `PROJECT_STATE.md` si le plan change |
| Blocage apparu ou levé | `PROJECT_STATE.md` : blocages, santé, diagramme |
| Tâche manuelle apparue ou réalisée | `docs/manual-tasks.md` ; `PROJECT_STATE.md` : tâches en attente |
| Périmètre modifié | `PROJECT_STATE.md` : backlog et avancement ; `DECISION_LOG.md` |
| Fin de phase | `PROJECT_STATE.md` : tableau des phases, diagramme, une entrée de journal |
| Fin de session | `PROJECT_STATE.md` : date, prochaine action, une entrée de journal |

Règles de mise à jour :

- Une mise à jour modifie les lignes concernées, elle ne réécrit pas le fichier. C'est ce qui
  la rend assez légère pour être faite à chaque événement.
- Un seul rédacteur : la session principale. Un sous-agent ne touche pas aux fichiers de suivi,
  il rend un compte rendu et la session principale le reporte.
- Un lot n'est "fait" qu'avec sa preuve : la commande et son résultat, ou l'identifiant du commit.
- Si l'outil affiche sa propre liste de tâches, la tenir à jour aussi : elle montre l'instant,
  `PROJECT_STATE.md` garde l'état d'une session à l'autre.
- Dans Claude Code, `.claude/hooks/rappel-suivi.sh` relance Claude une fois en fin de tour
  quand des fichiers du projet ont changé après la dernière mise à jour de `PROJECT_STATE.md` :
  il met le suivi à jour, ou dit en une phrase qu'il reste exact.
- "En direct" veut dire que le fichier est exact à tout moment. L'utilisateur le voit en
  ouvrant ou en rechargeant le fichier ; aucune notification n'est envoyée.

## 2. Le tableau de bord : `PROJECT_STATE.md`

L'ordre est fixe, pour que l'utilisateur trouve toujours la même chose au même endroit :

1. Snapshot : profil, phase courante, avancement chiffré, date, santé, prochaine action.
2. Vue d'ensemble : le diagramme des phases.
3. Avancement par phase : le tableau.
4. Backlog des incréments, puis lots en cours : qui fait quoi, sur quel modèle, dans quel état.
5. Décisions ouvertes, blocages, tâches manuelles en attente.
6. Journal.

- "Prochaine action" est assez précise pour être lancée sans poser de question.
- "Avancement" se compte sur les incréments du backlog : `7 lots sur 12 (58 %)`. Pas
  d'estimation au jugé, pas de durée inventée.
- Le fichier tient en 150 lignes. Au-delà on condense (section 4), on ne laisse pas grossir.
- Un tableau de bord créé avant cette règle reçoit le diagramme et le tableau des lots en cours
  à la première session qui le reprend.

## 3. Les diagrammes

Un diagramme Mermaid des phases ouvre le tableau de bord. Il s'affiche sur GitHub et dans les
aperçus Markdown qui prennent Mermaid en charge ; ailleurs, le tableau placé juste dessous dit
la même chose.

```mermaid
flowchart LR
  P0["0 Cadrage"] --> P1["1 Produit"] --> P2["2 Plan"] --> P3["3 Architecture"]
  P3 --> P4["4 Implémentation"] --> P5["5 Qualité"] --> P6["6 Mise en production"]
  classDef fait fill:#2e7d32,stroke:#1b5e20,color:#ffffff
  classDef encours fill:#f9a825,stroke:#f57f17,color:#000000
  classDef bloque fill:#c62828,stroke:#8e0000,color:#ffffff
  classDef afaire fill:#eceff1,stroke:#90a4ae,color:#263238
  class P0,P1 fait
  class P2 encours
  class P3,P4,P5,P6 afaire
```

- Changer un état, c'est déplacer l'identifiant d'une ligne `class` à une autre. Les phases et
  les liens ne bougent pas. Une ligne `class` sans identifiant se supprime.
- Quatre états seulement : `fait`, `encours`, `bloque`, `afaire`. Le diagramme et le tableau
  disent toujours la même chose ; en cas d'écart, corriger les deux dans le même tour.
- La couleur ne porte jamais seule l'information : le tableau donne l'état en toutes lettres.
- Quand la phase courante compte plus de trois lots, ajouter sous le premier diagramme celui
  des lots de cette phase, avec leurs dépendances et les mêmes classes. Il disparaît quand la
  phase est terminée.
- Pas de diagramme de Gantt ni de date prévue : une durée que personne n'a mesurée est une
  fausse information.
- Les schémas d'architecture et de données restent dans `docs/` (rôles 03 à 05). Ils se
  corrigent dans le tour où le code qu'ils décrivent change.

## 4. Journaux et comptes rendus : courts par construction

Un journal note ce qui a changé dans l'état du projet, pas ce que Claude a fait pour y arriver.

Une entrée du journal de session tient en trois lignes au plus, la plus récente en haut :

```
- 2026-12-10 : Inc-3 (facturation) terminé, 14 tests verts. Preuve : a1b2c3d. Suite : Inc-4.
```

N'entrent jamais dans un journal ni dans un compte rendu :

- le récit des étapes ("j'ai d'abord lu, puis modifié, puis relancé") ;
- la sortie des commandes, au-delà de l'extrait qui prouve un échec (10 lignes au plus) ;
- la liste des fichiers modifiés : git la donne ;
- le plan répété, le rappel du contexte, les règles recopiées ;
- le raisonnement d'une décision : il s'écrit une fois, dans `DECISION_LOG.md` ;
- les annonces ("voici le résumé"), les formules de politesse et les bilans de satisfaction.

Test avant d'écrire une ligne : change-t-elle ce que l'utilisateur comprend de l'état, ou ce
que la prochaine session doit faire ? Sinon elle ne s'écrit pas.

Condensation continue :

- Le journal garde les 10 dernières entrées. Les plus anciennes se fondent en une ligne par
  phase ou par incrément : `Phase 3 terminée le 2026-12-02 (commits a1b2c3d à e4f5a6b)`.
- Un lot terminé quitte le tableau des lots en cours ; son état et sa preuve restent dans le
  backlog.
- Une tâche manuelle réalisée se réduit à une ligne datée.
- Projet repris avec un suivi déjà long : le condenser est la première action de la session.
  Rien de ce qui est encore ouvert (décision, blocage, tâche manuelle) ne se perd en condensant.

## 5. La même sobriété dans tous les fichiers de suivi

| Fichier | Ce qu'il contient | Limite |
|---|---|---|
| `PROJECT_STATE.md` | l'état : où on en est, ce qui suit | 150 lignes |
| `DECISION_LOG.md` | le pourquoi des décisions structurantes | une ligne par champ, deux au plus |
| `docs/manual-tasks.md` | ce que l'utilisateur doit faire | un bloc par tâche ouverte, une ligne par tâche faite |
| `CHANGELOG.md` | ce qui change pour l'utilisateur du produit | une ligne par changement |
| Rapports de QA, de sécurité, de revue | les constats, leur preuve, le verdict | un constat par ligne, pas de méthode racontée |
| Compte rendu d'un sous-agent | statut, fichiers, vérifications, écarts | 15 à 25 lignes selon l'agent |
| Message de commit | ce qui change, et pourquoi si ce n'est pas évident | sujet de 72 caractères, corps facultatif |
| Message à l'utilisateur | le résultat, puis ce qui reste à faire ou à décider | rien de ce que les fichiers montrent déjà |

- Une information vit à un seul endroit : l'état dans `PROJECT_STATE.md`, le pourquoi dans
  `DECISION_LOG.md`, le comment dans le README et `docs/`, l'historique dans git. Ailleurs on
  renvoie vers elle, on ne la recopie pas.
- `DECISION_LOG.md` reçoit les décisions qui touchent l'architecture, les dépendances, la
  sécurité, le coût ou le comportement du produit. Un détail (nom, dossier, mise en forme) se
  lit dans le code et dans le commit : il ne s'y consigne pas.
- Une décision remplacée garde son entrée, avec le statut "Remplacée par ADR-NNN".

## 6. Contrôle avant de rendre la main

- [ ] La date et la "Prochaine action" du snapshot sont à jour.
- [ ] Le diagramme et le tableau des phases disent la même chose.
- [ ] Aucun lot n'est "en cours" sans que quelqu'un y travaille réellement.
- [ ] Chaque lot "fait" a sa preuve.
- [ ] Le journal a son entrée du jour et ne dépasse pas 10 entrées.
- [ ] `PROJECT_STATE.md` tient en 150 lignes.
