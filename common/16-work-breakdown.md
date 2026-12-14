# 16 - Découpage en petites parties

> Une petite part de travail part plus vite, réussit plus souvent du premier coup, se vérifie
> d'une seule commande et se corrige sans rien casser autour. Ce fichier fixe les tailles et la
> façon de couper. Lu par `00-ai-project-director` et `02-project-manager` au plan, puis au
> début de chaque incrément.
> Référence : `[[02-project-management]]`, `[[10-definition-of-done]]`, `[[11-delivery-speed]]`,
> `[[15-delegation-and-models]]`.

## 1. Quatre niveaux

| Niveau | Ce que c'est | Ce qu'il produit | Découpé |
|---|---|---|---|
| Jalon | Un état du produit que l'utilisateur peut essayer | Une démonstration | Dans le plan de réalisation |
| Incrément | Une capacité de bout en bout, visible pour l'utilisateur du produit | Une pull request | Dans le plan, en phase 2 |
| Lot | Une tâche pour un seul agent, sur des fichiers qui ne sont qu'à lui | Un commit vérifié | Au début de son incrément |
| Étape | Une modification suivie de sa vérification ciblée | Rien de visible | Par l'agent qui réalise le lot |

Le plan nomme tous les jalons et tous les incréments. Seuls les incréments du jalon en cours
sont découpés en lots : les suivants restent une ligne jusqu'à ce que leur tour approche, et
leur découpage profite de ce que les premiers ont appris.

## 2. Les tailles repères

Ce sont des plafonds, pas des objectifs. Plus petit reste meilleur, tant que la part a un
résultat qu'on peut vérifier.

Un incrément :

- se dit en une phrase qui commence par "on peut maintenant" ;
- couvre 1 à 3 user stories liées et se fait en 2 à 6 lots ;
- tient dans une pull request d'environ 400 lignes modifiées, hors fichiers générés, lockfile
  et instantanés de tests. Au-delà de 800, il aurait dû être coupé en deux.

Un lot :

- donne un seul résultat, vérifiable par une commande (un test, un build, un scan) ;
- porte 1 à 3 critères d'acceptation ;
- touche 8 fichiers au plus, ses tests compris, d'un seul côté d'une frontière (données, API,
  écran, CI) ;
- tient dans un brief de 30 lignes au plus (`[[15-delegation-and-models]]`, section 4).

Une part qui dépasse un plafond se coupe avant de partir. Une part qu'on ne sait pas vérifier
n'est pas prête.

## 3. Comment couper

Toujours en vertical d'abord : chaque incrément traverse les couches dont il a besoin (données,
API, écran, tests), jamais "toute la base" puis "tout l'écran".

Pour couper un incrément trop gros, dans cet ordre de préférence :

| Technique | Exemple |
|---|---|
| Le parcours nominal d'abord, les erreurs et les variantes ensuite | Payer par carte ; puis carte refusée ; puis remboursement |
| Une opération à la fois, la lecture en premier | Voir une fiche ; puis la créer ; puis la modifier |
| Une règle à la fois | Prix simple ; puis remises ; puis devises |
| Un type d'utilisateur à la fois | Client ; puis administrateur |
| Une forme de donnée à la fois | Texte seul ; puis image ; puis vidéo |
| Une exploration courte devant une inconnue | Essayer l'API du fournisseur ; puis l'intégrer |

Pour couper un incrément en lots :

1. **Le lot de contrat**, seul et en premier : types partagés, schéma de validation, migration,
   signatures des routes ou des repositories. Il est court et fige ce que les autres consomment.
2. **Les lots de réalisation**, en parallèle : un par côté de la frontière (API, écran, tâche de
   fond), chacun avec ses tests, sur des fichiers que personne d'autre ne touche.
3. **La vérification de l'incrément** : `verificateur` sur l'ensemble, avec les tests de bout
   en bout des parcours touchés.

- Un lot mécanique (renommage, déplacement, génération de types, mise en forme) part à part, en
  `haiku`.
- Une question ouverte (comportement d'une API tierce, choix entre deux bibliothèques) devient
  un lot d'exploration, confié à `eclaireur` ou à `expert`, avant le lot qui en dépend.
- Les fichiers partagés (lockfile, migrations, routeur, configuration) n'appartiennent qu'à un
  lot par incrément, en général le lot de contrat.

## 4. La conception aussi par petites parties

- La phase 3 fixe ce que tout le projet partage : architecture, entités et relations,
  conventions, bases du design system, et le contrat détaillé du premier jalon.
- Le contrat détaillé des jalons suivants (routes, champs, écrans) se fige dans le lot de
  contrat de chaque incrément, pas pour tout le backlog d'avance.
- Une découverte qui change ce qui est partagé (une entité, une convention) passe par
  `DECISION_LOG.md` et met à jour `docs/` dans le même tour.

## 5. Quand une part résiste

- Un lot rendu "partiel" ou "bloqué" se redécoupe d'abord : ce qui est fait reste, le reste
  repart en un ou deux lots plus petits, au même modèle. On ne monte de modèle
  (`[[15-delegation-and-models]]`, section 3) que si un lot déjà petit échoue encore.
- Une pull request de plus de 800 lignes, ou une revue qui trouve des défauts dans plusieurs
  lots, signale un découpage trop large : les incréments suivants de même nature se coupent
  plus fin.
- Deux lots qui doivent toucher le même fichier ne partent pas ensemble : le second attend, ou
  les deux n'en font qu'un.

## 6. Ce que le découpage ne coupe jamais

- Chaque lot porte ses tests : pas de lot "tests plus tard".
- La sécurité d'un incrément (validation, autorisation, RLS) est dans ses lots, pas dans un
  incrément à part.
- Un incrément n'est fait qu'avec sa Definition of Done complète (`[[10-definition-of-done]]`).

## 7. Contrôle avant de lancer un incrément

- [ ] Il se dit en une phrase : "on peut maintenant ...".
- [ ] Ses lots ont chacun un périmètre de fichiers, 1 à 3 critères et une commande de
      vérification.
- [ ] Aucun fichier n'appartient à deux lots ; le lot de contrat passe en premier.
- [ ] Chaque lot a son agent et son modèle (`[[15-delegation-and-models]]`).
- [ ] Les lots indépendants sont marqués pour partir ensemble ; les autres disent ce qu'ils
      attendent.
