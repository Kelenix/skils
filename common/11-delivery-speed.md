# 11 - Vitesse de livraison

> Aller vite sans rien retirer à la qualité : on supprime l'attente, la cérémonie et le travail
> refait, jamais les vérifications. Lu par `00-ai-project-director` au cadrage.
> Référence : `[[09-ai-working-rules]]`, `[[12-dependency-policy]]`,
> `[[15-delegation-and-models]]`.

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
2. Répartir ensuite des lots qui ne touchent pas les mêmes fichiers : un incrément vertical par
   lot, ou le front, le back et les tests d'un même incrément une fois le contrat figé.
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

## 6. Ce qui ralentit et qu'on supprime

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
