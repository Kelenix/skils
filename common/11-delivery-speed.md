# 11 - Vitesse de livraison

> Aller vite sans rien retirer à la qualité : on supprime l'attente, la cérémonie et le travail
> refait, jamais les vérifications. Lu par `00-ai-project-director` au cadrage.
> Référence : `[[07-git-workflow]]`, `[[09-ai-working-rules]]`, `[[12-dependency-policy]]`,
> `[[15-delegation-and-models]]`, `[[16-work-breakdown]]`.

## 1. Calibrer le projet avant de planifier

Dès la lecture de l'INTAKE, le director choisit un profil et le note dans `PROJECT_STATE.md`.
Le profil règle la quantité de cérémonie, jamais le niveau d'exigence. Si l'INTAKE impose un
profil, il s'applique. En cas d'hésitation entre deux profils, prendre le plus complet.

| Profil | Signaux | Conception | Documents de conception |
|---|---|---|---|
| EXPRESS | Un seul type d'utilisateur, 5 écrans ou moins, ni paiement ni donnée sensible | Phases 0 à 3 en une seule passe | Un seul `docs/plan.md` court |
| STANDARD | Plusieurs rôles, intégrations courantes, MVP classique | Phases 1 et 2 en une passe, phase 3 en une passe | `docs/architecture.md`, `docs/data-model.md`, `docs/design/design-system.md` |
| COMPLET | Multi-tenant, paiement, conformité, forte volumétrie ou reprise par une équipe tierce | Toutes les phases, un livrable par rôle | Tous les livrables des fiches de rôle |

Règles communes aux trois profils :

- Un rôle est une grille de lecture, pas forcément un document. En EXPRESS et STANDARD, les
  livrables cités dans les fiches de rôle deviennent des sections du document de conception.
- Une fiche de rôle se charge quand son sujet se présente, pas par principe.
- `18-documentation-pro` ne s'active que si l'INTAKE demande une documentation publiable, ou en
  profil COMPLET.
- Une seule validation utilisateur avant de coder : le plan de réalisation, questions comprises.

## 2. Un squelette qui tourne dès le premier incrément

- Créer le projet avec le générateur officiel (`create-next-app`, `flutter create`), jamais à la
  main : c'est plus rapide et aligné sur la version courante.
- Premier incrément : le parcours le plus court de bout en bout (un écran, une donnée lue en
  base, un test, la CI au vert). Tout le reste se greffe dessus.
- Générer plutôt qu'écrire : types depuis le schéma de base, composants ajoutés par CLI, code
  généré par les outils du framework, codemods officiels pour les migrations de version.

## 3. Ne jamais attendre l'utilisateur

- Toutes les questions du Question Gate en un seul lot, au cadrage.
- Toutes les tâches manuelles prévisibles (comptes, clés, domaine, certificats) annoncées dès le
  plan, pour que l'utilisateur les traite pendant que le développement avance.
- En attendant une clé ou un accès : développer contre une interface avec une implémentation
  locale (base locale, faux fournisseur), signalée comme temporaire dans `PROJECT_STATE.md`.
  Un blocage ne gèle que ce qui en dépend.

## 4. Paralléliser quand l'outil le permet

Vérifier d'abord que l'environnement expose réellement des sous-agents ou des sessions
parallèles. Sinon, exécuter en séquence sans le simuler. Le choix de l'agent, du modèle et le
format du brief sont dans `[[15-delegation-and-models]]`.

1. Figer en séquence ce qui est partagé : schéma et migrations, types et contrats, tokens du
   design system, conventions.
2. Répartir ensuite des lots qui ne touchent pas les mêmes fichiers, taillés selon
   `[[16-work-breakdown]]` : le lot de contrat d'abord, puis l'API, l'écran et leurs tests en
   parallèle. Deux petits incréments indépendants peuvent aussi avancer en même temps.
3. Un seul rédacteur par fichier. Le lockfile, les migrations et les contrats partagés ont un
   propriétaire unique.
4. Confier l'exploration (lecture de documentation, recherche dans le dépôt) et la revue à des
   contextes séparés : une revue faite par un contexte neuf voit ce que l'auteur ne voit plus.
5. Intégrer, puis lancer la vérification complète avant de déclarer l'incrément terminé.

## 5. Boucle de vérification courte

- Après chaque modification : typecheck, lint et tests du périmètre touché.
- À la porte d'incrément : suite complète, build de production, tests de bout en bout des
  parcours critiques.
- Ne pas relancer ce qui reste valide ; relancer tout ce que le changement a pu casser.
- Regarder le résultat réel (navigateur, émulateur, capture d'écran) dès qu'un outil le permet,
  au lieu de déduire l'interface depuis le code.
- Utiliser les outils disponibles dans la session (CLI du fournisseur, serveurs MCP, aperçu
  navigateur) après avoir vérifié qu'ils répondent. Ne jamais supposer un accès.

## 6. Enchaîner sans temps mort

Le temps se perd surtout entre deux lots : un feu vert, une CI, une revue, une fusion. Chaque
attente se double d'un travail qui avance.

- Un lot vérifié se commite et se pousse aussitôt sur la branche de son incrément. La pull
  request s'ouvre en brouillon dès le premier lot : la CI tourne pendant que les lots suivants
  avancent, et une erreur se voit au lot qui l'a causée (`[[07-git-workflow]]`, section "Qui
  commite et pousse").
- À la porte d'incrément, la revue `verificateur` et la CI partent en même temps. Quand
  l'incrément touche l'authentification, les droits, le paiement, des données personnelles ou
  une suppression de données, la revue de sécurité `expert` part avec elles, pas après.
- Pendant qu'une pull request attend sa fusion, l'incrément suivant démarre sur une branche
  empilée (`[[07-git-workflow]]`, section "Branches empilées"). Deux incréments d'avance au
  plus.
- Pendant que des sous-agents travaillent, la session principale écrit les briefs suivants,
  tient le suivi et prépare l'intégration.
- Ce qui est long à démarrer se lance en arrière-plan dès le début de la session et reste
  ouvert : installation des dépendances, émulateur, base locale, serveur de développement.
- La CI est rapide dès le squelette : dépendances en cache, étapes longues en jobs parallèles,
  passage dépassé d'une même pull request annulé. Le détail est dans la fiche du rôle qui écrit
  la CI.

## 7. Ce qui ralentit et qu'on supprime

- Un lot trop gros pour un seul passage d'agent : il revient partiel et se refait
  (`[[16-work-breakdown]]`).
- Une attente sans rien en parallèle : feu vert, CI, revue ou fusion (section 6).
- Une CI qui réinstalle tout à chaque passage.
- Les documents que personne ne lira : la documentation suit `[[03-documentation-rules]]` et
  le profil.
- Le code spéculatif : abstractions "pour plus tard", options non demandées.
- Les dépendances installées "au cas où" (voir `[[12-dependency-policy]]`).
- Ce qu'un générateur ou une CLI produit, réécrit à la main.
- Une question déjà tranchée dans `DECISION_LOG.md`, reposée.
- Une vérification complète relancée après un changement qui ne la concerne pas.

## Ce qui ne s'accélère jamais

Sécurité (RLS, validation et autorisation côté serveur, secrets), tests de la logique métier et
des chemins de sécurité, Definition of Done, honnêteté sur les échecs.
