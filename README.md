# AI Delivery Team - Système de Skills pour Claude

Ce dépôt fournit à Claude une **équipe complète de rôles experts** (architecte, dev senior,
UI/UX, chef de projet, cybersécurité, QA, DevOps, SEO/ASO, etc.) pour transformer un
**cahier des charges** en **produit fini, prêt à l'exécution**.

Il existe trois pistes indépendantes qui partagent un socle commun :

```
skils/
├── README.md                <- ce fichier
├── common/                  <- règles partagées (web + mobile + desktop)
├── agents/                  <- sous-agents Claude Code (eclaireur, executant, verificateur, expert)
├── hooks/                   <- contrôles automatiques Claude Code (finition, modèles, suivi)
├── scripts/                 <- création de projet et installation
├── tests/                   <- tests du kit, lancés aussi par GitHub Actions
├── web/                     <- Next.js + Supabase + Vercel + GitHub
│   ├── SKILL.md             <- point d'entrée (skill auto-déclenché)
│   ├── skills/00..18        <- rôles experts (le « cerveau » du skill)
│   └── templates/           <- MODÈLES à copier dans ton projet :
│       ├── CLAUDE.md            (config projet -> racine du projet)
│       ├── INTAKE.md           (cahier des charges -> racine du projet)
│       ├── PROJECT_STATE.md    (tableau de bord -> racine du projet)
│       └── DECISION_LOG.md     (décisions, rempli par Claude)
├── mobile/                  <- Flutter + Riverpod + Supabase
│   ├── SKILL.md
│   ├── skills/00..18
│   └── templates/           <- mêmes modèles (CLAUDE.md, INTAKE.md, …)
└── desktop/                 <- Flutter Windows + Riverpod + Drift/SQLite (local-first)
    ├── SKILL.md
    ├── skills/00..18
    └── templates/           <- mêmes modèles (CLAUDE.md, INTAKE.md, …)
```

> **Templates = modèles vierges** : ils restent ici. Pour un vrai projet, tu en fais des
> **copies** (CLAUDE.md et INTAKE.md à la racine de ton projet) que tu remplis.

## Comment ça marche

1. **Tu décris ton projet** dans `templates/INTAKE.md` (copié à la racine de ton projet).
2. **Claude lit le `SKILL.md`** correspondant (web, mobile ou desktop). C'est l'orchestrateur.
3. L'orchestrateur (`00-ai-project-director`) **calibre le projet** (EXPRESS, STANDARD ou
   COMPLET), puis **génère un plan de réalisation** : qui fait quoi, par où commencer/finir,
   et active les rôles **phase par phase**.
4. À chaque phase, Claude **charge uniquement le fichier de rôle utile** (chargement
   progressif) : il ne lit pas tout d'un coup, pour rester précis et économe en contexte.
5. Claude **prend toutes les décisions raisonnables** seul, les **consigne** dans
   `DECISION_LOG.md`, et **ne pose une question** que si l'impact est métier, financier ou
   fonctionnel important (voir `common/09-ai-working-rules.md`).
6. L'avancement est suivi **en direct** dans `PROJECT_STATE.md`, déposé dès la création du
   projet : tuiles d'état et diagrammes en couleur, avec leur légende. Tu vois où en est le
   projet en ouvrant ce fichier, et le travail est **reprenable** à tout moment, même dans une
   nouvelle session.
7. Les lots indépendants partent vers des **sous-agents**, chacun sur le plus petit modèle qui
   convient. Fable n'est jamais choisi automatiquement : toi seul le sélectionnes.
8. Des **contrôles automatiques** veillent pendant le travail : finition de chaque fichier
   écrit, modèle de chaque sous-agent, mise à jour du suivi en fin de tour.

## Démarrage rapide

```powershell
# 1. Depuis le dossier skils, initialiser un nouveau projet :
#    (Platform : web | mobile | desktop)
.\scripts\new-project.ps1 -Platform web -Path "C:\chemin\vers\mon-projet"
# 2. Remplir INTAKE.md (ton cahier des charges) dans le projet créé.
# 3. Dans Claude Code : « Lis INTAKE.md et lance le projet selon le skill. »
```

> Détails et méthode manuelle : voir **« Créer un nouveau projet »** en bas de ce fichier.

## Stack par défaut (modifiable dans l'INTAKE)

| Couche            | Web                                  | Mobile                          | Desktop (Windows)                     |
|-------------------|--------------------------------------|---------------------------------|---------------------------------------|
| Langage           | TypeScript                           | Dart                            | Dart                                  |
| Framework         | Next.js (App Router)                 | Flutter                         | Flutter (desktop Windows)             |
| État              | Server Components + Server Actions (TanStack Query à la demande) | Riverpod | Riverpod                    |
| Données / BaaS    | Supabase (Postgres, Auth, Storage)   | Supabase                        | Drift/SQLite local (Supabase si cloud)|
| Validation        | Zod                                  | freezed + validators            | freezed + validators                  |
| UI                | Tailwind CSS + shadcn/ui             | Material 3 + design system maison | Material 3 + window_manager / intégration OS |
| Tests             | Vitest + Playwright                  | flutter_test + integration_test | flutter_test + integration_test       |
| CI/CD & livraison | GitHub Actions + Vercel              | GitHub Actions + Fastlane       | GitHub Actions + MSIX / installeur signé |

> Claude peut proposer une autre techno si le cahier des charges le justifie : il documente
> alors le choix dans `DECISION_LOG.md`.
>
> Ce tableau donne les choix par défaut, pas une liste d'installation. Au démarrage, seul le
> **socle** est installé (framework, langage, outillage de qualité, CI). Chaque autre brique
> attend son déclencheur, décrit dans `skills/03-*-architect.md`, et s'installe dans sa version
> stable du moment (`common/12-dependency-policy.md`).

## Réglages par défaut

| Réglage | Ce que fait Claude | Règle |
|---|---|---|
| Vitesse | Calibre le projet, livre d'abord un squelette qui tourne de bout en bout, annonce les tâches manuelles dès le plan, n'attend jamais une CI, une revue ou une fusion sans avancer sur autre chose, parallélise seulement si l'outil le permet | `common/11-delivery-speed.md` |
| Découpage | Coupe le projet en jalons, en incréments courts (une capacité qu'on peut montrer, une pull request) et en petits lots (un agent, 8 fichiers au plus, une commande de vérification, un commit) ; un lot qui résiste se redécoupe avant de monter de modèle | `common/16-work-breakdown.md` |
| Commits | Commite et pousse chaque lot vérifié sur la branche de l'incrément, sans attendre ton feu vert ; ouvre la pull request en brouillon dès le premier lot ; `main` ne change que par pull request | `common/07-git-workflow.md` |
| Dépendances | Installe le socle, puis chaque paquet au moment où une exigence le demande, en version stable vérifiée au registre | `common/12-dependency-policy.md` |
| Finition | Écarte les tics d'IA dans tout ce que le projet produit (interface, contenus, e-mails, textes de référencement, code, doc) : tiret long, flèches et guillemets typographiques, emojis décoratifs, dégradé violet, thème d'origine du kit, slogans passe-partout ; un contrôle signale chaque écart typographique dès l'écriture du fichier | `common/13-anti-ai-slop.md` |
| Espaces Admin et Utilisateur | Construit chaque espace connecté (administration, espace client ou membre), en web et en desktop, autour d'une barre latérale : entrées selon le rôle, repliable en icônes, tiroir sur petit écran ; masquer une entrée ne dispense pas de vérifier les droits | `common/17-dashboard-sidebar.md` |
| Suivi | Met à jour `PROJECT_STATE.md` à chaque lot démarré, terminé ou bloqué, avec des diagrammes en couleur (phases, incréments, lots, ce qui t'attend) ; garde journaux et comptes rendus courts ; un rappel en fin de tour si des fichiers ont changé sans que le suivi suive | `common/14-live-tracking.md` |
| Sous-agents et modèles | Confie les lots à quatre sous-agents, chacun sur son modèle (`haiku`, `sonnet`, `opus`) ; ne choisit jamais Fable à ta place, et un contrôle refuse tout sous-agent hors de ces trois modèles | `common/15-delegation-and-models.md` |

> Le profil du projet, la documentation publiable, qui commite et pousse sur les branches de
> travail (Claude par défaut, ou toi) et qui fusionne les pull requests (toi par défaut, ou
> Claude) se règlent dans l'INTAKE (section "Préférences de décision"). Les repères de versions
> de `common/12-dependency-policy.md` sont datés : à rafraîchir quand l'écosystème bouge.

## Aller plus vite

Claude enchaîne les lots sans attendre (`common/11-delivery-speed.md`, section 6). Le reste de
l'attente dépend de toi :

- **Laisse Claude committer et pousser** sur les branches de travail (le défaut de l'INTAKE)
  et, si tu veux, fusionner ses pull requests (`CLAUDE` dans l'INTAKE).
- **Écris AUTONOME** en lançant le projet : Claude enchaîne l'implémentation et ne t'interrompt
  que sur un impact fort.
- **Autorise une fois pour toutes** les commandes de vérification du projet, pour que Claude
  n'attende pas ton accord à chaque test : `/permissions` dans Claude Code, ou la liste
  `permissions.allow` de `.claude/settings.json`. Par exemple `Bash(npm run *)` sur le web,
  `Bash(flutter test *)` et `Bash(flutter analyze *)` sur mobile et desktop, et
  `Bash(git commit *)` si Claude commite.
- **Repars d'une conversation neuve** après chaque incrément fusionné (`/clear`) :
  `PROJECT_STATE.md` suffit à reprendre, et une conversation courte répond plus vite.

## Suivi, sous-agents et modèles

**Suivre le projet.** Ouvre `PROJECT_STATE.md` à la racine du projet. Il existe dès la
création : le script le dépose, phase 0 en cours. En haut, cinq tuiles disent l'essentiel
(phase, incréments faits, santé, blocages, ce qui t'attend) ; dessous, un diagramme par sujet :
les phases, les incréments groupés par priorité, qui fait quoi en ce moment (agent et modèle),
et ce qui attend ta décision ou ton action. Le même code couleur partout, rappelé par une
légende : vert fait, bleu en cours, ambre à toi, rouge bloqué, contour pointillé à faire.
Claude le met à jour à chaque lot démarré, terminé ou bloqué. Les diagrammes sont en Mermaid :
ils s'affichent sur GitHub, et dans VS Code avec l'extension "Markdown Preview Mermaid Support".
Journaux et comptes rendus tiennent en quelques lignes : ce qui a changé, la preuve, la suite
(`common/14-live-tracking.md`).

**Sous-agents.** Le script installe quatre fiches dans `.claude/agents/` du projet. Claude leur
confie les lots selon la taille du projet et la difficulté de la tâche
(`common/15-delegation-and-models.md`) :

| Agent | Modèle | Rôle |
|---|---|---|
| `eclaireur` | `haiku` | Chercher, lire, résumer. Ne modifie rien |
| `executant` | `sonnet` | Réaliser un lot borné et le vérifier |
| `verificateur` | `sonnet` | Passer lint, types, tests, build et scans de finition. Ne modifie rien |
| `expert` | `opus` | Architecture, sécurité, bug qui résiste, revue d'un lot risqué |

**Fable reste ton choix.** Aucune fiche, aucun réglage et aucun appel ne nomme Fable. Pour
l'utiliser, tu le sélectionnes toi-même avec `/model fable` : seule ta session principale
tourne alors dessus, le travail délégué reste sur `haiku`, `sonnet` ou `opus`. Ce qui le
garantit :

1. chaque fiche porte un modèle explicite, jamais `inherit` ;
2. un contrôle automatique refuse, avant qu'il démarre, tout sous-agent qui ne tournerait pas
   sur `haiku`, `sonnet` ou `opus` : modèle demandé hors de ces trois, agent sans modèle fixé
   (l'agent d'exploration intégré par exemple), fork. Claude relance alors avec un modèle
   autorisé ;
3. `.claude/settings.json` désactive les deux agents intégrés qui reprennent toujours le modèle
   de la session, le fork (copie de la conversation) et l'agent de plan, et fixe
   `CLAUDE_CODE_SUBAGENT_MODEL` à `sonnet` pour un sous-agent lancé sans modèle.

Ces verrous t'appartiennent : pour en lever un, retire son bloc de `.claude/settings.json`.
Pour ta session principale, `/model opusplan` donne une bascule automatique sans Fable : Opus
en mode plan, Sonnet à l'exécution.

**Contrôles automatiques.** Le script installe trois contrôles dans `.claude/hooks/`, que
Claude Code lance de lui-même :

| Moment | Contrôle | Effet |
|---|---|---|
| Après chaque fichier écrit ou modifié | `controle-finition.sh` | Signale à Claude les caractères qu'un clavier ne tape pas (tiret long, guillemets courbes, flèches, emojis), ligne par ligne ; Claude corrige aussitôt |
| Avant chaque lancement de sous-agent | `controle-modele.sh` | Refuse un modèle autre que `haiku`, `sonnet` ou `opus`, un agent sans modèle fixé, le fork |
| À la fin de chaque tour | `rappel-suivi.sh` | Si des fichiers ont changé après la dernière mise à jour de `PROJECT_STATE.md`, Claude reprend la main une fois pour le mettre à jour |

Chaque contrôle prend environ un dixième de seconde. Un texte qui doit garder ces caractères
(citation, langue étrangère, contenu fourni) s'inscrit dans
`.claude/hooks/finition-exceptions.txt`. Sous Windows, Claude Code lance ces contrôles dans Git
Bash, installé avec Git for Windows : sans lui, il bloque aussi les sous-agents, et le script
d'installation t'en avertit.

**Projet déjà créé.** Relance `.\scripts\new-project.ps1` avec la même plateforme et le même
chemin, sans `-Force` : les skills, les fiches d'agents et les contrôles sont mis à jour ;
`CLAUDE.md`, `INTAKE.md`, `PROJECT_STATE.md`, ta liste d'exceptions et un `settings.json` existant sont conservés
(le script affiche alors les réglages à y ajouter, dont le bloc `hooks` à reprendre de
`hooks/settings.reference.json`). Recopie ensuite dans ton `CLAUDE.md` les lignes "Suivi en direct" et "Sous-agents
et modèles" et la section "Compact instructions" du modèle `templates/CLAUDE.md`. À la session
suivante, Claude passe ton `PROJECT_STATE.md` au format en diagrammes et condense son journal.

## Principe directeur

> **Livrer un produit fini, propre, scalable et sécurisé, avec le moins de code nécessaire,
> jamais le moins de code possible.** Lisibilité et simplicité priment sur la concision brute.

---

## Créer un nouveau projet

À chaque nouveau projet, tu installes les skills dans le projet, puis tu remplis ton cahier
des charges. Deux méthodes : automatique (recommandée) ou manuelle.

### Méthode A - automatique (script)

Depuis le dossier `skils`, lance le script avec la plateforme et le dossier cible :

```powershell
# Application WEB
.\scripts\new-project.ps1 -Platform web -Path "C:\Users\LionelDJOUAKA\Documents\SVILUPPO\mon-app"

# Application MOBILE
.\scripts\new-project.ps1 -Platform mobile -Path "C:\Users\LionelDJOUAKA\Documents\SVILUPPO\mon-app"

# Logiciel DESKTOP (Windows)
.\scripts\new-project.ps1 -Platform desktop -Path "C:\Users\LionelDJOUAKA\Documents\SVILUPPO\mon-logiciel"
```

Le script crée le dossier du projet, copie `common/` + la bonne plateforme (`web`, `mobile` ou
`desktop`) dans `.claude/skills/`, et dépose `CLAUDE.md`, `INTAKE.md` et `PROJECT_STATE.md` à
la racine. (Option `-Force` pour écraser un `CLAUDE.md`/`INTAKE.md` existant ; le tableau de
bord, lui, n'est jamais écrasé.) Il installe aussi les sous-agents
dans `.claude/agents/`, les contrôles dans `.claude/hooks/`, et crée `.claude/settings.json`
s'il n'existe pas.

### Méthode B - manuelle

```powershell
$skills = "C:\Users\LionelDJOUAKA\Documents\SVILUPPO\skils"
$proj   = "C:\chemin\vers\mon-projet"           # ton nouveau projet
New-Item -ItemType Directory -Force "$proj\.claude\skills" | Out-Null
Copy-Item "$skills\common" "$proj\.claude\skills\" -Recurse -Force
Copy-Item "$skills\web"    "$proj\.claude\skills\" -Recurse -Force   # ou \mobile ou \desktop
Copy-Item "$skills\web\templates\CLAUDE.md" "$proj\CLAUDE.md" -Force # ou \mobile\ ou \desktop\
Copy-Item "$skills\web\templates\INTAKE.md" "$proj\INTAKE.md" -Force # ou \mobile\ ou \desktop\
Copy-Item "$skills\web\templates\PROJECT_STATE.md" "$proj\PROJECT_STATE.md" # idem ; pas s'il existe déjà
New-Item -ItemType Directory -Force "$proj\.claude\agents" | Out-Null
Copy-Item "$skills\agents\*.md" "$proj\.claude\agents\" -Force       # sous-agents Claude Code
New-Item -ItemType Directory -Force "$proj\.claude\hooks" | Out-Null
Copy-Item "$skills\hooks\*.sh", "$skills\hooks\finition-exceptions.txt" "$proj\.claude\hooks\" -Force
Copy-Item "$skills\hooks\settings.reference.json" "$proj\.claude\settings.json"
```

La dernière ligne crée `.claude/settings.json` : modèle des sous-agents, fork et agent de plan
désactivés, contrôles branchés. Si ton projet a déjà ce fichier, ne la lance pas : ajoutes-y à
la main les blocs `env`, `permissions` et `hooks` de `hooks/settings.reference.json`.

### Ce que tu obtiens

```
mon-projet/
├── .claude/
│   ├── skills/
│   │   ├── common/      <- règles partagées
│   │   └── web/         <- la plateforme choisie (web OU mobile OU desktop)
│   ├── agents/          <- sous-agents : eclaireur, executant, verificateur, expert
│   ├── hooks/           <- contrôles automatiques : finition, modèles, suivi
│   └── settings.json    <- réglages des sous-agents et des contrôles (créé s'il manque)
├── CLAUDE.md            <- config projet (lue automatiquement par Claude)
├── INTAKE.md            <- À REMPLIR avec ton cahier des charges
└── PROJECT_STATE.md     <- tableau de bord, tenu à jour par Claude
```

> `PROJECT_STATE.md` arrive au nom du dossier et à la date du jour, phase 0 en cours ; une
> relance du script ne l'écrase jamais, même avec `-Force`. `DECISION_LOG.md` n'est pas
> copié : **Claude le crée tout seul** au démarrage.

### Ensuite (les 3 étapes)

1. **Remplir `INTAKE.md`** avec ton cahier des charges (et le nom du projet dans `CLAUDE.md`).
2. **Ouvrir le projet dans Claude Code.**
3. **Dire à Claude :** « Lis INTAKE.md et lance le projet selon le skill. »

Claude lit alors `CLAUDE.md` + le skill, reformule le besoin, propose un plan, puis exécute
phase par phase. Par défaut il présente le plan et attend ton feu vert
(`PLAN_PUIS_VALIDATION`) ; écris `AUTONOME` dans `CLAUDE.md` si tu veux qu'il enchaîne seul.

## SaaS Factory et Codex

Le dossier [`saas-factory/`](saas-factory/README.md) complète les skills existants avec un suivi de projet plus poussé : validation du périmètre, tâches et preuves QA, actions manuelles, reprise, et livraison configurable vers GitHub Actions/VPS Hostinger. Il réutilise les rôles de `web/skills/` et `common/` au lieu de les dupliquer.

Depuis PowerShell, installe-le dans un dépôt SaaS avec :

```powershell
.\scripts\install-saas-factory.ps1 -Path 'C:\chemin\vers\mon-saas'
```

Dans Codex, demande ensuite : `$saas-factory Démarre le projet depuis <chemin-vers-le-cahier-des-charges>.` L'installation et les instructions sont décrites dans `saas-factory/README.md`.

## Tests du kit

Le dossier `tests/` vérifie le kit lui-même. GitHub Actions le lance sous Linux et sous Windows
à chaque push sur `main` et à chaque pull request (`.github/workflows/tests.yml`).

| Test | Ce qu'il vérifie |
|---|---|
| `tests/verrous.sh` | Les trois contrôles de `hooks/`, avec des entrées simulées comme celles de Claude Code : modèles acceptés ou refusés, caractères signalés, exceptions, rappel de suivi |
| `tests/coherence.sh` | Le kit : aucun caractère de la règle 13, aucune référence vers un fichier absent, le même code couleur partout, modèles des trois plateformes alignés, fiches d'agents, fins de ligne et encodage |
| `tests/installation.ps1` | `scripts/new-project.ps1` et `scripts/install-saas-factory.ps1` dans des dossiers temporaires : ce qui est déposé, ce qui est conservé à la relance, ce qui est refusé |

Pour les lancer sur ton poste après une modification du kit, depuis le dossier skils : les deux
premiers dans Git Bash (sous Windows, le `bash` de PowerShell peut être celui de WSL),

```bash
bash tests/verrous.sh
bash tests/coherence.sh
```

le troisième dans PowerShell.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tests\installation.ps1
```

Chaque test affiche une ligne PASS ou FAIL par contrôle, puis un bilan, et se termine en erreur
s'il compte au moins un FAIL.


DevStation
Kelenix - Manage your projects, simply