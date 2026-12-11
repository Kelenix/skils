# 01 - Standards de code

> Socle commun. Détails spécifiques dans les rôles ingénieurs. Référence : `[[08-clean-architecture]]`.

## Lisibilité avant tout

- Le code se lit comme une phrase. **Nommer pour l'intention**, pas pour l'implémentation.
- Une fonction = une responsabilité. Si on doit la décrire avec « et », la découper.
- Longueur indicative : fonctions ≤ 40 lignes, fichiers ≤ 400 lignes. Au-delà, justifier ou découper.
- Pas d'abréviations obscures. `user` pas `usr`, `index` pas `i` (sauf boucle locale triviale).

## Nommage (conventions)

| Élément              | Web (TS)            | Mobile (Dart)        |
|----------------------|---------------------|----------------------|
| Variables/fonctions  | `camelCase`         | `camelCase`          |
| Classes/Types        | `PascalCase`        | `PascalCase`         |
| Constantes           | `SCREAMING_SNAKE`   | `lowerCamelCase`     |
| Fichiers             | `kebab-case.ts`     | `snake_case.dart`    |
| Booléens             | préfixe `is/has/can`| préfixe `is/has/can` |

## Règles transverses

- **Typage strict.** TS en mode `strict`, Dart sans `dynamic` non justifié. Pas de `any`.
- **Pas de nombres/chaînes magiques.** Extraire en constantes nommées.
- **Immutabilité par défaut.** `const`/`final` ; éviter la mutation partagée.
- **Early return** plutôt que des `if` imbriqués profonds.
- **Commentaires = le pourquoi, pas le quoi.** Le code dit *ce qu'il fait* ; le commentaire
  explique *pourquoi* quand ce n'est pas évident.
- **Pas de logique dans l'UI.** La vue affiche ; la logique vit dans des services/hooks/providers.
- **Aucune trace de génération.** Pas de commentaire qui paraphrase le code, raconte la
  modification ou s'adresse au lecteur ; pas de fichier de bilan non demandé (voir
  `[[13-anti-ai-slop]]`).
- **DRY raisonné.** Factoriser après la 2ᵉ répétition réelle, pas par anticipation.

## Qualité automatisée (obligatoire)

- Web : ESLint + Prettier, ou Biome seul (un outil au lieu de deux), au choix de l'architecte.
- Flutter : `dart format` et `flutter analyze` avec les lints officiels.
- Hooks pre-commit : format + lint + typecheck (voir `[[07-git-workflow]]`).
- **Aucun warning ignoré sans commentaire justificatif** (`// ignore: reason`).

## Gestion des dépendances

Règle complète : `[[12-dependency-policy]]`. L'essentiel :

- Une dépendance répond à une exigence identifiée et s'installe quand elle sert, pas avant.
- Préférer le langage, la plateforme et ce qui est déjà installé.
- Version stable courante vérifiée au registre, jamais écrite de mémoire ; lockfile versionné.
- Tout ajout hors socle est consigné dans `DECISION_LOG.md` (besoin servi, alternative écartée).
- Les paquets inutilisés sont retirés à chaque porte d'incrément.
