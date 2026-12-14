# 14 - Suivi en direct et journaux courts

> Le suivi sert à deux choses : que l'utilisateur voie où en est le projet en ouvrant un seul
> fichier, et que le travail reprenne sans relire la conversation. Ce qui ne sert ni l'un ni
> l'autre n'y entre pas. Rôle pilote : `00-ai-project-director`.
> Référence : `[[02-project-management]]`, `[[03-documentation-rules]]`,
> `[[07-git-workflow]]`, `[[15-delegation-and-models]]`.

## 1. Mettre à jour à chaque événement

Le suivi se met à jour dans le tour où l'événement se produit, avant de passer à la suite.
Jamais en bloc à la fin d'une phase : entre deux mises à jour l'utilisateur ne voit rien, et
une session interrompue perd l'état.

| Événement | À mettre à jour tout de suite |
|---|---|
| Lot démarré | `PROJECT_STATE.md` : le lot entre dans "En cours : qui fait quoi" ; tuiles si la phase ou l'incrément change |
| Lot confié à un sous-agent, puis rendu | `PROJECT_STATE.md` : agent, modèle et état du lot dans "qui fait quoi" |
| Lot terminé et vérifié | `PROJECT_STATE.md` : état et preuve dans "Incréments", compteurs des tuiles et des colonnes, détail de la phase, prochaine action ; `CHANGELOG.md` si le changement se voit ; docs concernées |
| Pull request prête, puis fusionnée | `PROJECT_STATE.md` : état de la pull request dans "qui fait quoi" (`toi` quand l'utilisateur fusionne, voir `[[07-git-workflow]]`), colonne "PR à fusionner" et tuile "À toi" ; après la fusion, incrément `fait` avec sa preuve |
| Décision structurante | `DECISION_LOG.md` : une entrée ; `PROJECT_STATE.md` si le plan change, et dans "À toi" si l'utilisateur doit trancher |
| Blocage apparu ou levé | `PROJECT_STATE.md` : état `bloque` du noeud concerné, colonne "Blocages", tuiles santé et blocages |
| Tâche manuelle apparue ou réalisée | `docs/manual-tasks.md` ; `PROJECT_STATE.md` : colonne "Tâches manuelles", tuile "À toi" |
| Périmètre modifié | `PROJECT_STATE.md` : "Incréments" et compteurs ; `DECISION_LOG.md` |
| Fin de phase | `PROJECT_STATE.md` : diagramme des phases, tuile "Phase", une entrée de journal |
| Fin de session | `PROJECT_STATE.md` : date, prochaine action, une entrée de journal |

Règles de mise à jour :

- Une mise à jour modifie les lignes concernées, elle ne réécrit pas le fichier. C'est ce qui
  la rend assez légère pour être faite à chaque événement.
- Les événements d'un même tour (plusieurs lots lancés ensemble, un lot rendu et le suivant
  confié) se reportent en une seule modification du fichier.
- Un seul rédacteur : la session principale. Un sous-agent ne touche pas aux fichiers de suivi,
  il rend un compte rendu et la session principale le reporte.
- Un lot n'est "fait" qu'avec sa preuve : la commande et son résultat, l'identifiant du commit
  ou la pull request fusionnée.
- Si l'outil affiche sa propre liste de tâches, la tenir à jour aussi : elle montre l'instant,
  `PROJECT_STATE.md` garde l'état d'une session à l'autre.
- Dans Claude Code, `.claude/hooks/rappel-suivi.sh` relance Claude une fois en fin de tour
  quand des fichiers du projet ont changé après la dernière mise à jour de `PROJECT_STATE.md` :
  il met le suivi à jour, ou dit en une phrase qu'il reste exact.
- "En direct" veut dire que le fichier est exact à tout moment. L'utilisateur le voit en
  ouvrant ou en rechargeant le fichier ; aucune notification n'est envoyée.

## 2. Le tableau de bord : `PROJECT_STATE.md`

Le script d'installation le dépose dès la création du projet, depuis le modèle
`templates/PROJECT_STATE.md` de la plateforme : phase 0 en cours, code couleur en place. S'il
manque, Claude le crée depuis ce modèle avant toute autre action ; dans un modèle copié à la
main, `NOM-DU-PROJET` et `AAAA-MM-JJ` deviennent le nom du projet et la date du jour. L'ordre
est fixe, pour que l'utilisateur trouve toujours la même chose au même endroit :

1. **En un coup d'oeil** : cinq tuiles (phase, incréments faits, santé, blocages, à toi) et la
   légende du code couleur ; dessous, la prochaine action, le profil et la date.
2. **Phases** : chaque phase avec une ligne de détail (date, chiffre clé, verdict de la porte).
3. **Incréments** : une colonne par groupe de priorité, dans l'ordre d'exécution ; le titre de
   chaque colonne compte ses incréments faits (`MVP : 3 sur 8`).
4. **En cours : qui fait quoi** : l'incrément ou la phase en cours et ses lots, avec l'agent,
   le modèle et l'état de chacun ; une flèche pointillée `attend` marque une dépendance.
5. **À toi** : les décisions à prendre, les blocages, les pull requests à fusionner et les trois
   tâches manuelles les plus proches ; les autres se comptent dans une case qui renvoie à
   `docs/manual-tasks.md`.
6. **Journal**.

- "Prochaine action" est assez précise pour être lancée sans poser de question.
- Les compteurs se font sur le backlog : `7 sur 12`. Pas d'estimation au jugé, pas de durée
  inventée.
- Le fichier tient en 160 lignes. Au-delà on condense le journal (section 4), puis les groupes
  d'incréments terminés.
- Un tableau de bord à l'ancien format (tableaux des phases, du backlog et des lots) passe à
  ce format à la première session qui le reprend : les tableaux deviennent les diagrammes, et
  rien de ce qui est encore ouvert ne se perd.

## 3. Les diagrammes et le code couleur

Chaque section, journal excepté, est un diagramme Mermaid. Ils s'affichent sur GitHub, et dans
VS Code avec l'extension "Markdown Preview Mermaid Support". Ailleurs, le texte reste lisible :
libellés et lignes `class`.

Cinq états, le même code partout. Chaque bloc porte ces cinq lignes, recopiées telles quelles
même quand un état n'y sert pas encore :

```
  classDef fait fill:#0aac23,stroke:#067a18,color:#ffffff
  classDef encours fill:#257de0,stroke:#0f4a96,color:#ffffff,stroke-width:3px
  classDef toi fill:#fbb315,stroke:#8a5a00,color:#0b0b0b,stroke-width:3px
  classDef bloque fill:#dc3c3d,stroke:#7a1414,color:#ffffff,stroke-width:3px
  classDef afaire fill:none,stroke:#8c8c8c,stroke-dasharray:5 3
```

| État | Classe | Aspect | Sens |
|---|---|---|---|
| fait | `fait` | vert plein | terminé et vérifié, preuve à l'appui |
| en cours | `encours` | bleu plein, bordure épaisse | quelqu'un y travaille maintenant |
| à toi | `toi` | ambre plein, bordure épaisse | attend une décision, une tâche ou l'attention de l'utilisateur |
| bloqué | `bloque` | rouge plein, bordure épaisse | ne peut pas avancer |
| à faire | `afaire` | contour gris pointillé | pas commencé |

Deux classes de mise en page s'y ajoutent : `titre` (`fill:none,stroke:none,font-weight:bold`)
pour les titres de colonne, `groupe` (`fill:none,stroke:#8c8c8c`) pour les cadres. Les couleurs
restent lisibles en thème clair comme en thème sombre. La légende "Code couleur" vit dans le
premier diagramme et ne change pas.

- Changer un état : déplacer l'identifiant d'une ligne `class` à une autre, et corriger dans le
  même tour la ligne de détail et les compteurs (tuiles, titres de colonne). Une ligne `class`
  vide se supprime.
- La couleur ne porte jamais seule l'information : vert et rouge se confondent pour un
  daltonien. Le plein ou le contour, la bordure épaisse et la ligne de détail la doublent ; un
  noeud qui demande quelque chose le dit : `bloqué : raison`, `à toi : ce qui est attendu`,
  `en cours : 3 lots`, `fait : a1b2c3d`.
- Libellé : identifiant et nom court sur la première ligne, détail sur la deuxième, 24
  caractères au plus par ligne (au-delà, Mermaid coupe la ligne). `<br/>` entre les lignes,
  aucune autre balise, ni guillemet double ni `#` dans le texte. Le nom complet reste dans le
  planning.
- Identifiants des noeuds : lettres et chiffres ASCII (`P4`, `I12`, `L2`), jamais `end`.
- Les colonnes ("Incréments", "À toi") sont des chaînes qui partent d'un titre ; elles restent
  alignées en haut, dans l'ordre d'écriture :

```
  c2["MVP : 1 sur 3"] ~~~ I5["Inc-5 Partie rapide<br/>fait : a1b2c3d"] --> I6["Inc-6 Vies, pièces<br/>en cours : 2 lots"]
  I6 --> I7["Inc-7 Hors ligne"]
```

- Un lot terminé reste vert dans "qui fait quoi" jusqu'à la fin de son incrément ; le
  diagramme passe ensuite à l'incrément suivant.
- Plus de 30 incréments : un groupe terminé se résume en une case `fait`.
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
- Un incrément terminé quitte "qui fait quoi" ; sa preuve reste dans sa case du diagramme
  "Incréments".
- Une tâche manuelle réalisée se réduit à une ligne datée.
- Projet repris avec un suivi déjà long : le condenser est la première action de la session.
  Rien de ce qui est encore ouvert (décision, blocage, tâche manuelle) ne se perd en condensant.

## 5. La même sobriété dans tous les fichiers de suivi

| Fichier | Ce qu'il contient | Limite |
|---|---|---|
| `PROJECT_STATE.md` | l'état : où on en est, ce qui suit | 160 lignes |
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

- [ ] La date et la "Prochaine action" sont à jour.
- [ ] Tuiles, diagrammes et compteurs disent la même chose : un incrément fait est vert partout
      et compté.
- [ ] Aucun noeud n'est `encours` sans que quelqu'un y travaille réellement.
- [ ] Chaque incrément `fait` porte sa preuve ; chaque noeud `bloque` ou `toi` dit ce qui manque.
- [ ] Le journal a son entrée du jour et ne dépasse pas 10 entrées.
- [ ] `PROJECT_STATE.md` tient en 160 lignes.
