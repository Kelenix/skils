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
│   ├── templates/           ← INTAKE, PROJECT_STATE, DECISION_LOG
│   └── skills/00..18        ← rôles experts, dans l'ordre des phases
└── mobile/                  ← Flutter + Riverpod + Supabase
    ├── SKILL.md
    ├── templates/
    └── skills/00..18
```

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

```text
1. Copier le dossier web/ (ou mobile/) dans .claude/skills/ de ton projet,
   ou laisser ce dépôt accessible à Claude.
2. Copier templates/INTAKE.md → INTAKE.md à la racine du projet, et le remplir.
3. Dire à Claude : « Lis INTAKE.md et lance le projet selon le skill. »
```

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
