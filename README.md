# AI Delivery Team — Système de Skills pour Claude

Ce dépôt fournit à Claude une **équipe complète de rôles experts** (architecte, dev senior,
UI/UX, chef de projet, cybersécurité, QA, DevOps, SEO/ASO, etc.) pour transformer un
**cahier des charges** en **produit fini, prêt à l'exécution**.

Il existe deux pistes indépendantes qui partagent un socle commun :

```
skils/
├── README.md                ← ce fichier
├── common/                  ← règles partagées (web + mobile)
├── web/                     ← Next.js + Supabase + Vercel + GitHub
│   ├── SKILL.md             ← point d'entrée (skill auto-déclenché)
│   ├── skills/00..18        ← rôles experts (le « cerveau » du skill)
│   └── templates/           ← MODÈLES à copier dans ton projet :
│       ├── CLAUDE.md            (config projet → racine du projet)
│       ├── INTAKE.md           (cahier des charges → racine du projet)
│       ├── PROJECT_STATE.md    (suivi, rempli par Claude)
│       └── DECISION_LOG.md     (décisions, rempli par Claude)
└── mobile/                  ← Flutter + Riverpod + Supabase
    ├── SKILL.md
    ├── skills/00..18
    └── templates/           ← mêmes modèles (CLAUDE.md, INTAKE.md, …)
```

> **Templates = modèles vierges** : ils restent ici. Pour un vrai projet, tu en fais des
> **copies** (CLAUDE.md et INTAKE.md à la racine de ton projet) que tu remplis.

## Comment ça marche

1. **Tu décris ton projet** dans `templates/INTAKE.md` (copié à la racine de ton projet).
2. **Claude lit le `SKILL.md`** correspondant (web ou mobile). C'est l'orchestrateur.
3. L'orchestrateur (`00-ai-project-director`) **génère un plan de réalisation** : qui fait
   quoi, par où commencer/finir, et active les rôles **phase par phase**.
4. À chaque phase, Claude **charge uniquement le fichier de rôle utile** (chargement
   progressif) — il ne lit pas tout d'un coup, pour rester précis et économe en contexte.
5. Claude **prend toutes les décisions raisonnables** seul, les **consigne** dans
   `DECISION_LOG.md`, et **ne pose une question** que si l'impact est métier, financier ou
   fonctionnel important (voir `common/09-ai-working-rules.md`).
6. L'avancement est suivi dans `PROJECT_STATE.md` → le travail est **reprenable** à tout
   moment, même dans une nouvelle session.

## Démarrage rapide

```powershell
# 1. Depuis le dossier skils, initialiser un nouveau projet :
.\scripts\new-project.ps1 -Platform web -Path "C:\chemin\vers\mon-projet"
# 2. Remplir INTAKE.md (ton cahier des charges) dans le projet créé.
# 3. Dans Claude Code : « Lis INTAKE.md et lance le projet selon le skill. »
```

> Détails et méthode manuelle : voir **« Créer un nouveau projet »** en bas de ce fichier.

## Stack par défaut (modifiable dans l'INTAKE)

| Couche            | Web                                  | Mobile                          |
|-------------------|--------------------------------------|---------------------------------|
| Langage           | TypeScript                           | Dart                            |
| Framework         | Next.js (App Router)                 | Flutter                         |
| État              | React Server Components + TanStack Query | Riverpod                    |
| Backend / BaaS    | Supabase (Postgres, Auth, Storage)   | Supabase                        |
| Validation        | Zod                                  | freezed + validators            |
| UI                | Tailwind CSS + shadcn/ui             | Material 3 + design system maison |
| Tests             | Vitest + Playwright                  | flutter_test + integration_test |
| CI/CD             | GitHub Actions + Vercel              | GitHub Actions + Fastlane       |

> Claude peut proposer une autre techno si le cahier des charges le justifie — il documente
> alors le choix dans `DECISION_LOG.md`.

## Principe directeur

> **Livrer un produit fini, propre, scalable et sécurisé — avec le moins de code nécessaire,
> jamais le moins de code possible.** Lisibilité et simplicité priment sur la concision brute.

---

## Créer un nouveau projet

À chaque nouveau projet, tu installes les skills dans le projet, puis tu remplis ton cahier
des charges. Deux méthodes : automatique (recommandée) ou manuelle.

### Méthode A — automatique (script)

Depuis le dossier `skils`, lance le script avec la plateforme et le dossier cible :

```powershell
# Application WEB
.\scripts\new-project.ps1 -Platform web -Path "C:\Users\LionelDJOUAKA\Documents\SVILUPPO\mon-app"

# Application MOBILE
.\scripts\new-project.ps1 -Platform mobile -Path "C:\Users\LionelDJOUAKA\Documents\SVILUPPO\mon-app"
```

Le script crée le dossier du projet, copie `common/` + la bonne plateforme dans
`.claude/skills/`, et dépose `CLAUDE.md` + `INTAKE.md` à la racine. (Option `-Force` pour
écraser un `CLAUDE.md`/`INTAKE.md` existant.)

### Méthode B — manuelle

```powershell
$skills = "C:\Users\LionelDJOUAKA\Documents\SVILUPPO\skils"
$proj   = "C:\chemin\vers\mon-projet"           # ton nouveau projet
New-Item -ItemType Directory -Force "$proj\.claude\skills" | Out-Null
Copy-Item "$skills\common" "$proj\.claude\skills\" -Recurse -Force
Copy-Item "$skills\web"    "$proj\.claude\skills\" -Recurse -Force   # ou \mobile
Copy-Item "$skills\web\templates\CLAUDE.md" "$proj\CLAUDE.md" -Force # ou \mobile\
Copy-Item "$skills\web\templates\INTAKE.md" "$proj\INTAKE.md" -Force # ou \mobile\
```

### Ce que tu obtiens

```
mon-projet/
├── .claude/skills/
│   ├── common/      ← règles partagées
│   └── web/         ← la plateforme choisie (web OU mobile)
├── CLAUDE.md        ← config projet (lue automatiquement par Claude)
└── INTAKE.md        ← À REMPLIR avec ton cahier des charges
```

> `PROJECT_STATE.md` et `DECISION_LOG.md` ne sont pas copiés : **Claude les crée tout seul**
> au démarrage.

### Ensuite (les 3 étapes)

1. **Remplir `INTAKE.md`** avec ton cahier des charges (et le nom du projet dans `CLAUDE.md`).
2. **Ouvrir le projet dans Claude Code.**
3. **Dire à Claude :** « Lis INTAKE.md et lance le projet selon le skill. »

Claude lit alors `CLAUDE.md` + le skill, reformule le besoin, propose un plan, puis exécute
phase par phase. Par défaut il présente le plan et attend ton feu vert
(`PLAN_PUIS_VALIDATION`) ; écris `AUTONOME` dans `CLAUDE.md` si tu veux qu'il enchaîne seul.
