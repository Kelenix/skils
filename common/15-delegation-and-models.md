# 15 - Délégation aux sous-agents et choix du modèle

> Aller plus vite et dépenser moins de tokens : chaque lot part dans un contexte séparé, sur le
> plus petit modèle qui le fait bien. La session principale garde le plan, les décisions,
> l'intégration et le suivi. Lu par `00-ai-project-director` au cadrage, puis à chaque lot.
> Référence : `[[11-delivery-speed]]`, `[[14-live-tracking]]`, `[[09-ai-working-rules]]`,
> `[[16-work-breakdown]]`.

## 1. Fable : choix manuel de l'utilisateur, jamais automatique

Seul l'utilisateur choisit Fable, à la main (`/model fable` dans Claude Code). Aucun mécanisme
de ces skills ne le sélectionne à sa place.

- Aucun fichier d'agent, appel de délégation, fichier de réglages ni script écrit par Claude ne
  nomme Fable, ni par son alias ni par un identifiant de modèle.
- Tout sous-agent porte un modèle explicite parmi `haiku`, `sonnet` et `opus`. Jamais
  `inherit`, jamais de champ `model` absent : un sous-agent sans modèle prend celui de la
  session principale, donc Fable quand l'utilisateur l'a choisi.
- Un appel à un agent intégré de l'outil (exploration, agent généraliste) passe lui aussi un
  alias explicite, pour la même raison. Pour explorer, `eclaireur` passe avant l'agent intégré.
- Le fork (copie de la conversation dans un sous-agent) tourne toujours sur le modèle de la
  session : Claude n'en lance pas. L'agent de plan intégré hérite lui aussi de ce modèle :
  `expert` tient son rôle. Le script d'installation désactive les deux (section 8).
- Claude ne change pas le modèle de la session principale et ne réclame pas Fable. Si un lot
  résiste au niveau `opus`, il le déclare en blocage, avec ce qui a été tenté, et laisse
  l'utilisateur décider.
- Quand l'utilisateur travaille en Fable, la session principale tourne sur son choix et les
  lots délégués restent sur `haiku`, `sonnet` ou `opus`. C'est aussi là que se fait
  l'économie : le modèle le plus cher ne fait qu'orchestrer.

## 2. Quand déléguer

Déléguer coûte un brief et un contexte neuf : le sous-agent ne voit ni la conversation ni ce
qui vient d'être décidé, et il dépense ses propres tokens. On délègue quand le gain dépasse
ce coût.

| Situation | Décision |
|---|---|
| Modification de quelques lignes, question rapide, réglage itératif avec l'utilisateur | La session principale le fait |
| Travail dont le brief serait plus long que l'exécution | La session principale le fait |
| Exploration large : localiser du code, lire de la documentation ou des journaux | `eclaireur` |
| Lot d'implémentation indépendant, contrat figé, fichiers disjoints | `executant`, en parallèle des autres lots |
| Passage des portes : lint, types, tests, build, scans de finition | `verificateur` |
| Choix d'architecture, revue de sécurité, bug qui résiste, lot risqué à relire | `expert` |
| Revue de son propre travail | Un contexte neuf : `verificateur` ou `expert` |

Le nombre de lots confiés en même temps suit le profil du projet (`[[11-delivery-speed]]`) :

| Profil | Délégation |
|---|---|
| EXPRESS | Un sous-agent à la fois : exploration au besoin, vérification finale |
| STANDARD | 2 ou 3 lots en parallèle par incrément, plus une vérification indépendante |
| COMPLET | Jusqu'à 5 lots en parallèle, découpés par incrément vertical ; revue `expert` des lots sensibles |

Au-delà, l'intégration et les tokens coûtent plus que le temps gagné.

## 3. Quel modèle pour quel lot

Du moins cher au plus cher : `haiku`, `sonnet`, `opus`. On prend le premier qui fait bien le lot.

| Niveau | Pour quoi | Agent |
|---|---|---|
| `haiku` | Chercher, inventorier, lire et résumer ; lot purement mécanique (renommage, déplacement, mise en forme) | `eclaireur` ; `executant` appelé avec le modèle `haiku` pour le mécanique |
| `sonnet` | Réaliser un lot bien spécifié, écrire les tests et la documentation, passer les portes | `executant`, `verificateur` |
| `opus` | Décider sous incertitude : architecture, modèle de données, sécurité, concurrence et synchronisation, performance, cause d'un bug qui résiste | `expert` |

- Montée de niveau : un lot rendu "partiel" ou "bloqué" se redécoupe d'abord en lots plus
  petits, ou se relance une fois au même niveau avec un brief corrigé (`[[16-work-breakdown]]`,
  section 5). S'il échoue encore, il monte d'un niveau. Après `opus`, c'est un blocage à
  remonter (section 1).
- Descente de niveau : un lot confié à `opus` qui n'a demandé aucun arbitrage aurait dû partir
  en `sonnet`. En tenir compte pour les lots suivants de même nature.
- Effort de raisonnement : celui de la fiche d'agent (`low` pour explorer, `medium` pour
  réaliser et vérifier, `high` pour l'expert). On ne le monte pas par réflexe.
- Alias plutôt qu'identifiants datés : `haiku`, `sonnet` et `opus` suivent les nouvelles
  versions, la règle ne se périme pas.
- Le modèle de la session principale appartient à l'utilisateur. `opusplan` (Opus en mode plan,
  Sonnet à l'exécution) lui donne une bascule automatique intégrée à Claude Code, sans Fable ;
  c'est lui qui l'active (`/model opusplan`).

## 4. Le brief

Le sous-agent part d'un contexte neuf. Tout ce qu'il doit savoir est dans le brief, sous forme
de chemins à lire plutôt que de contenu recopié.

```
Objectif : <une phrase, le résultat attendu>
Périmètre : <fichiers ou dossiers autorisés> ; ne pas toucher à <le reste>
À lire d'abord : <chemins : contrat, schéma, règle, exemple à imiter>
Contrat figé : <types, signatures, schéma, tokens du design system>
Critères d'acceptation : <ceux de l'incrément qui concernent ce lot>
Vérification : <commandes à lancer avant de rendre>
Interdits : dépendance non listée, fichiers de suivi, commit ou push
Rendu : <format et longueur attendus>
```

Un brief qui ne peut pas remplir "Périmètre" et "Critères d'acceptation" signale un lot pas
encore prêt : le préciser avant de le confier. Un brief de plus de 30 lignes signale un lot
trop gros : le couper (`[[16-work-breakdown]]`).

## 5. Le rendu et l'intégration

- Le compte rendu est court (`[[14-live-tracking]]`) : statut, fichiers touchés, vérifications
  avec leur résultat réel, écarts, points à décider.
- Un compte rendu est une déclaration, pas une preuve. Avant de marquer le lot "fait", la
  session principale relit le diff et relance la commande clé, ou confie ce contrôle à
  `verificateur`. Les scans de `[[13-anti-ai-slop]]` en font partie.
- Un seul rédacteur par fichier. Le manifeste de dépendances, le lockfile, les migrations, les
  contrats partagés et les fichiers de suivi n'ont qu'un propriétaire : la session principale,
  ou le lot qu'elle désigne.
- Un sous-agent ne lance pas d'autres sous-agents : la session principale répartit, pour garder
  la vue d'ensemble et la maîtrise du coût.
- Pendant qu'un lot tourne, la session principale avance sur un travail indépendant. Elle
  n'annonce jamais le résultat d'un lot qui n'est pas rendu.
- Après intégration de lots parallèles : vérification complète de l'incrément
  (`[[11-delivery-speed]]`, section 5), puis mise à jour du suivi.
- Chaque délégation se voit dans `PROJECT_STATE.md` : lot, agent, modèle, état.

## 6. Économie de tokens

- Lire juste ce qu'il faut : chercher avant d'ouvrir, lire le passage utile plutôt que le
  fichier entier, charger la fiche de rôle de la phase en cours et pas les autres.
- Sortir du contexte principal ce qui est verbeux : exploration, journaux, sorties de tests,
  lecture de documentation. Le sous-agent lit, la session principale ne reçoit que le résumé.
- Fichiers de suivi courts (`[[14-live-tracking]]`) : ils sont relus à chaque session.
- Ne pas relire un fichier qu'on vient d'écrire, ne pas relancer une vérification que le
  changement ne concerne pas.
- Des briefs précis : un brief vague se paie en allers-retours.
- Entre deux sujets sans rapport, proposer à l'utilisateur de repartir d'une session neuve :
  `PROJECT_STATE.md` suffit à reprendre.
- Ne pas multiplier les agents pour un travail qu'un seul contexte fait bien : chaque
  sous-agent ajoute ses propres requêtes.

## 7. Quand l'outil n'a pas de sous-agents

Vérifier d'abord ce que la session expose réellement. Sans outil de délégation :

- exécuter les mêmes lots en séquence, dans la session principale, avec le brief comme liste de
  contrôle ;
- ne jamais écrire qu'un agent a fait un travail que la session a fait elle-même ;
- le modèle est alors celui que l'utilisateur a choisi pour la session ; les règles de compte
  rendu court et de suivi s'appliquent telles quelles.

Dans un autre outil que Claude Code, garder les trois niveaux (léger, standard, fort) avec les
modèles de cet outil, après avoir vérifié qu'il permet de choisir le modèle d'un sous-agent.
Le modèle que l'utilisateur se réserve n'entre jamais dans la bascule automatique.

## 8. Installation dans Claude Code

`scripts/new-project.ps1` dépose dans le projet :

- `.claude/agents/eclaireur.md`, `executant.md`, `verificateur.md` et `expert.md` : les quatre
  fiches, chacune avec son modèle et son effort ;
- `.claude/hooks/` : les contrôles automatiques, dont `controle-modele.sh` (ci-dessous) ;
- `.claude/settings.json`, s'il n'existe pas, copié de `hooks/settings.reference.json` :
  - `CLAUDE_CODE_SUBAGENT_MODEL` à `sonnet` : modèle d'un sous-agent lancé sans modèle (agent
    généraliste, agent ajouté sans champ `model`). Ce réglage seul ne change pas les agents
    intégrés d'exploration et de plan ;
  - `Agent(fork)` et `Agent(Plan)` dans `permissions.deny` : Claude ne peut plus lancer ces deux
    agents, qui reprennent toujours le modèle de la session ;
  - les `hooks` qui branchent les contrôles : modèles (ci-dessous), finition
    (`[[13-anti-ai-slop]]`), suivi (`[[14-live-tracking]]`).

`controle-modele.sh` tourne avant chaque lancement de sous-agent et refuse l'appel :

- quand le paramètre `model` n'est pas `haiku`, `sonnet` ou `opus` ;
- quand ni l'appel ni la fiche de l'agent ne fixent l'un de ces trois modèles : agent
  d'exploration intégré lancé sans modèle, agent généraliste, fiche à `inherit` ;
- pour tout fork, qui garde le modèle de la session même avec un paramètre `model`.

Le sous-agent refusé ne démarre pas : Claude reçoit le motif et relance avec un modèle
autorisé. Le paramètre `model` de l'appel prime sur la fiche : `executant` appelé avec `haiku`
tourne sur Haiku. Seul l'utilisateur lève un verrou, en retirant son bloc de
`.claude/settings.json`. Sous Windows, Claude Code lance les contrôles dans Git Bash (installé
avec Git for Windows) ; sans lui, il bloque les lancements de sous-agents.

Un agent ajouté au projet suit la même règle : un champ `model` explicite, hors Fable.

## 9. Contrôle

À la racine du projet, aucune des deux commandes ne doit rien afficher. La première cherche le
modèle réservé et l'héritage, la seconde les fiches sans modèle explicite. `--no-index` lit les
fichiers tels qu'ils sont sur le disque, même si `.claude/` est ignoré par Git.

```
git grep --no-index -nIiE 'fable|^model: *inherit' -- .claude/agents .claude/settings.json '.claude/hooks/*.sh'
git grep --no-index -LP '^model: *(haiku|sonnet|opus)\s*$' -- '.claude/agents/*.md'
```

Le verrou se teste sans lancer de sous-agent, dans bash (Git Bash sous Windows). La commande
affiche le refus, puis `2` :

```
printf '{"tool_name":"Agent","tool_input":{"subagent_type":"Explore"}}' | bash .claude/hooks/controle-modele.sh; echo $?
```

## Repères vérifiés le 2026-12-10

Source : documentation de Claude Code (https://code.claude.com/docs/en/sub-agents,
https://code.claude.com/docs/en/model-config, https://code.claude.com/docs/en/costs). À relire
quand l'outil évolue.

- Un sous-agent est un fichier Markdown à frontmatter YAML dans `.claude/agents/`. `name` et
  `description` sont obligatoires ; `model`, `effort`, `tools` et `disallowedTools` facultatifs.
- Ordre de résolution du modèle : paramètre `model` de l'appel (un alias), champ `model` de la
  fiche, variable `CLAUDE_CODE_SUBAGENT_MODEL`, modèle de la session principale.
- Cette variable seule ne change pas le modèle des agents intégrés Explore et Plan. Un fork
  tourne sur le modèle de la session.
- Une règle `Agent(nom)` dans `permissions.deny` empêche Claude de lancer cet agent, intégré ou
  non.
- Alias : `haiku`, `sonnet`, `opus`, `fable`. Aucun compte n'a Fable comme modèle par défaut.
- Un sous-agent démarre sans l'historique de la conversation : il reçoit sa fiche, le brief et
  les fichiers `CLAUDE.md` du projet, sauf si sa fiche porte `omitClaudeMd: true` (cas de
  `eclaireur`).
- Chaque sous-agent envoie ses propres requêtes, en plus de celles de la session principale.

## Repères vérifiés le 2026-12-11 : contrôles automatiques

Source : https://code.claude.com/docs/en/hooks. À relire quand l'outil évolue.

- Un hook `PreToolUse` reçoit en JSON le nom de l'outil et ses paramètres ; pour l'outil de
  délégation (`Agent`, anciennement `Task`) : `subagent_type`, `model`, `prompt`.
- Un code de sortie 2 bloque l'appel et transmet la sortie d'erreur à Claude.
- Un matcher fait seulement de lettres, de chiffres et de `|` est une liste exacte :
  `Agent|Task` ne vise pas `TaskCreate`.
- Les hooks des fichiers de réglages tournent aussi dans les sous-agents.
- `CLAUDE_PROJECT_DIR` donne la racine du projet. Avec `"shell": "bash"`, la commande tourne
  dans Git Bash sous Windows ; si Git Bash manque, un hook `PreToolUse` bloque l'appel.
