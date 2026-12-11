# 13 - Zéro tic d'IA

> Un produit livré ne doit pas se reconnaître comme "généré". Cette règle vaut pour chaque
> site, application mobile, logiciel desktop et SaaS créé avec ces skills, quels que soient la
> pile, le profil (EXPRESS compris) et le rôle actif. Elle s'applique d'office : l'INTAKE n'a
> pas à la demander, et un lot confié à un sous-agent y est soumis comme les autres.
> Lue par tout rôle qui produit quelque chose qu'un utilisateur final ou un développeur verra.
>
> La charte du projet prime (INTAKE, section Design & marque). Si elle impose un élément écarté
> ici, on la suit et on le consigne dans `DECISION_LOG.md`.

## Portée : tout ce que le projet produit

| Surface | Ce que cela couvre |
|---|---|
| Interface | écrans, composants, états vides, messages d'erreur, textes alternatifs |
| Contenus | pages, articles, FAQ, données de démonstration et de seed |
| Messages sortants | e-mails transactionnels, notifications push, SMS, PDF et exports générés |
| Référencement et diffusion | titres et descriptions SEO, Open Graph, données structurées, fiche de store, notes de version |
| Code | commentaires, noms, journaux applicatifs, messages de commit |
| Documentation et suivi | README, docs, `PROJECT_STATE.md`, `DECISION_LOG.md`, rapports, comptes rendus |

Trois cas à part :

- Contenu fourni par le client (textes, charte, logos) : il est repris tel quel. Un écart avec
  cette règle se signale, il ne se corrige pas en silence.
- Projet repris en cours de route : la règle s'applique à tout fichier créé ou modifié. Le
  nettoyage du reste se propose comme un lot séparé, jamais en passant.
- Fichiers tiers ou générés (licences, bibliothèques embarquées, lockfiles) : on n'y touche pas.

## 1. Typographie : ce qui se tape au clavier

Écartés par défaut sur toutes les surfaces du tableau ci-dessus.

| Écarté | À la place |
|---|---|
| Tiret cadratin et demi-cadratin (U+2014, U+2013) | virgule, deux-points, parenthèses ou deux phrases ; trait d'union `-` pour un intervalle |
| Flèches Unicode (U+2190 à U+21FF) | `->` en contexte technique, un verbe dans une phrase, une icône du jeu d'icônes dans l'interface |
| Apostrophes et guillemets courbes (U+2018, U+2019, U+201C, U+201D) | `'` et `"` |
| Emojis et symboles décoratifs (coches, étoiles, fusées, étincelles) | rien, ou une icône du design system si elle porte un sens |
| Puce typographique (U+2022) | une vraie liste Markdown ou HTML |

Les accents et la ponctuation normale de la langue du produit restent obligatoires.

## 2. Textes d'interface et contenus

- Écrire avec les mots du métier du client (ceux de l'INTAKE), pas ceux d'une publicité. Dire ce
  que fait le produit.
- Écartés : slogans passe-partout ("Libérez le potentiel de...", "Révolutionnez votre...",
  "la solution tout-en-un", "sans effort", "propulsé par l'IA" quand l'IA n'est pas la
  fonctionnalité), séries de trois adjectifs, opposition "ce n'est pas X, c'est Y", points
  d'exclamation en série, majuscule à chaque mot d'un titre français, "N'hésitez pas à".
- Aucune fausse preuve : pas de témoignage, de chiffre, de note, d'avis ni de logo client
  inventés. Si le contenu réel manque : texte neutre marqué provisoire et tâche manuelle
  "fournir le contenu". Pas de lorem ipsum livré.
- Bouton : verbe et objet ("Créer la facture"). Erreur : ce qui s'est passé et quoi faire.
- Données d'exemple crédibles pour le domaine, jamais `test123` ou `foo` dans une démo livrée.

## 3. Identité visuelle

Avant le premier écran, écrire la **direction visuelle** en quelques lignes dans le design
system : d'où vient la palette (charte, secteur, références de l'INTAKE), quelle police et
pourquoi, quelle densité, quels rayons, quel ton. Sans charte fournie, proposer une direction
déduite du domaine et de la cible, pas le style par défaut de l'outil.

Réflexes à écarter :

- dégradé violet, indigo ou bleu-rose ; texte en dégradé ; halos et taches floues ;
  glassmorphism décoratif ; fond sombre avec accents néon ;
- thème d'origine du kit laissé tel quel : palette neutre et rayon par défaut de shadcn/ui,
  `Colors.blue` ou la graine `deepPurple` du modèle Flutter, Material non thémé ;
- police prise par défaut sans la choisir (Inter, Roboto, police système) ;
- page type : héros centré, trois cartes avec icône, bandeau de logos, témoignages, appel à
  l'action en dégradé ;
- cartes partout, mêmes arrondis et même ombre douce ; badges et pastilles décoratifs ;
- emojis à la place d'icônes ; icône sans rapport avec l'action ;
- animation d'apparition sur chaque bloc ; survol qui agrandit tout ;
- image générique sans lien avec le produit ; image générée présentée comme une photo réelle.

À faire à la place :

- palette : une couleur de marque, des neutres légèrement teintés, les couleurs d'état ; le
  tout en tokens (OKLCH côté web, `ColorScheme` explicite côté Flutter), contrastes AA vérifiés ;
- typographie : une police choisie pour le produit (deux au plus), échelle de tailles définie,
  fichiers embarqués localement (`next/font`, asset Flutter) ;
- hiérarchie par l'espace, la taille et la graisse avant la couleur et les effets ;
- mise en page dictée par le contenu et la tâche : un tableau de bord n'est pas une page
  d'accueil commerciale.

## 4. Code

- Commentaires : pas de paraphrase du code, pas de bannière, pas de trace de conversation
  ("comme demandé", "version corrigée", "nouveau"), pas de récit de la modification.
- Pas de `try/catch` qui avale l'erreur "par sécurité", ni de valeur de repli silencieuse qui
  masque un bug (voir `[[06-error-handling]]`).
- Pas d'abstraction à implémentation unique, de paramètre jamais utilisé, de fonction écrite
  "pour plus tard", de fichier fourre-tout `utils` ou `helpers`.
- Pas de fichier de bilan non demandé (`SUMMARY.md`, `IMPLEMENTATION_NOTES.md`, `CHANGES.md`) :
  l'état du projet va dans `PROJECT_STATE.md`.
- Pas de `console.log` ou `print` de mise au point laissé, pas d'emoji dans les logs.
- Noms du domaine (`invoice`, `tenant`), pas `data`, `item`, `handleClick2`, `newFunction`.
- Commits : Conventional Commits, phrase sobre, sans emoji (voir `[[07-git-workflow]]`).

## 5. Documentation

- Titres sobres, sans emoji. Pas de gras à chaque ligne. Une liste seulement pour ce qui est
  une liste.
- Pas d'introduction ni de conclusion de remplissage ("Dans ce document, nous allons...",
  "En résumé").
- README : ce que c'est, comment le lancer, comment le configurer. Pas de liste de
  fonctionnalités décorée, pas de badge inutile.
- Chaque information à un seul endroit.

## 6. Contrôle avant de dire "fait"

1. Scan typographique à la racine du projet. Aucune sortie : conforme. Chaque ligne restante
   est corrigée, ou justifiée (charte, donnée de test qui vérifie justement l'Unicode).

   ```
   git grep --untracked -nP '[\x{2013}\x{2014}\x{2018}\x{2019}\x{201C}\x{201D}\x{2022}\x{2190}-\x{21FF}\x{2600}-\x{27BF}\x{2B00}-\x{2BFF}\x{1F000}-\x{1FAFF}]' -- . ':!INTAKE.md' ':!CLAUDE.md' ':!AGENTS.md' ':!.claude' ':!.agents' ':!*.lock' ':!*-lock.*' ':!*.svg'
   ```

2. Réflexes visuels. Chaque occurrence doit être justifiée par la direction visuelle.

   ```
   git grep --untracked -nE 'from-(purple|violet|indigo|fuchsia|pink)-|bg-(gradient|linear)-to-|bg-clip-text|backdrop-blur' -- '*.tsx' '*.jsx' '*.css'
   git grep --untracked -nE 'Colors\.(blue|purple|deepPurple|indigo)|seedColor: *Colors\.' -- '*.dart'
   ```

3. Relire les textes d'interface : le client dirait-il cette phrase à l'un de ses clients ?
4. Regarder le rendu réel (capture ou aperçu, clair et sombre, étroit et large), pas seulement
   le code.

Les commandes fonctionnent telles quelles dans bash et dans PowerShell. L'INTAKE, `CLAUDE.md`,
`AGENTS.md` et les fichiers du skill sont exclus : ils ne font pas partie du produit livré.

Ce contrôle n'attend pas la fin du projet :

- dans Claude Code, `.claude/hooks/controle-finition.sh` passe le scan typographique sur chaque
  fichier que Claude écrit ou modifie et lui renvoie aussitôt les lignes à corriger. Il ne voit
  pas les fichiers produits par une commande (générateur, formateur, copie) : le scan complet
  reste dû ;
- il fait partie de la Definition of Done de chaque incrément (`[[10-definition-of-done]]`) ;
- un lot rendu par un sous-agent le passe avant d'être marqué fait
  (`[[15-delegation-and-models]]`) ;
- en profil STANDARD et COMPLET, le scan typographique tourne aussi en CI, après le lint, dans
  une étape bash de la forme `if git grep -nP '<motif>' -- <chemins>; then exit 1; fi` : le
  build échoue dès qu'une ligne sort. Un contenu fourni par le client vit dans un dossier
  exclu du scan, en CI comme dans `.claude/hooks/finition-exceptions.txt`, et l'exclusion est
  notée dans `DECISION_LOG.md`.
