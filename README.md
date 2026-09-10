# AI Delivery Team — Skills System for Claude

This repository provides Claude with a **complete team of expert roles** (architect, senior dev,
UI/UX, project manager, cybersecurity, QA, DevOps, SEO/ASO, etc.) to transform a
**specification document** into a **finished product, ready for execution**.

There are two independent tracks that share a common foundation:

```
skils/
├── README.md                ← this file
├── common/                  ← shared rules (web + mobile)
├── web/                     ← Next.js + Supabase + Vercel + GitHub
│   ├── SKILL.md             ← entry point (auto-triggered skill)
│   ├── skills/00..18        ← expert roles (the "brain" of the skill)
│   └── templates/           ← TEMPLATES to copy into your project:
│       ├── CLAUDE.md            (project config → project root)
│       ├── INTAKE.md           (specification → project root)
│       ├── PROJECT_STATE.md    (tracking, filled by Claude)
│       └── DECISION_LOG.md     (decisions, filled by Claude)
└── mobile/                  ← Flutter + Riverpod + Supabase
    ├── SKILL.md
    ├── skills/00..18
    └── templates/           ← same templates (CLAUDE.md, INTAKE.md, …)
```

> **Templates = blank models**: they stay here. For a real project, you make
> **copies** (CLAUDE.md and INTAKE.md at the root of your project) that you fill in.

## How it works

1. **You describe your project** in `templates/INTAKE.md` (copied to the root of your project).
2. **Claude reads the corresponding `SKILL.md`** (web or mobile). It's the orchestrator.
3. The orchestrator (`00-ai-project-director`) **generates a delivery plan**: who does
   what, where to start/finish, and activates roles **phase by phase**.
4. At each phase, Claude **loads only the relevant role file** (progressive
   loading) — it doesn't read everything at once, in order to stay precise and economical with context.
5. Claude **makes all reasonable decisions** on its own, **records them** in
   `DECISION_LOG.md`, and **only asks a question** when the impact is significant for the business, financial or
   functional dimension (see `common/09-ai-working-rules.md`).
6. Progress is tracked in `PROJECT_STATE.md` → work is **resumable** at any
   time, even in a new session.

## Quick start

```powershell
# 1. From the skils folder, initialize a new project:
.\scripts\new-project.ps1 -Platform web -Path "C:\path\to\my-project"
# 2. Fill in INTAKE.md (your specification) in the created project.
# 3. In Claude Code: "Read INTAKE.md and launch the project according to the skill."
```

> Details and manual method: see **"Creating a new project"** at the bottom of this file.

## Default stack (modifiable in the INTAKE)

| Layer             | Web                                  | Mobile                          |
|-------------------|--------------------------------------|---------------------------------|
| Language          | TypeScript                           | Dart                            |
| Framework         | Next.js (App Router)                 | Flutter                         |
| State             | React Server Components + TanStack Query | Riverpod                    |
| Backend / BaaS    | Supabase (Postgres, Auth, Storage)   | Supabase                        |
| Validation        | Zod                                  | freezed + validators            |
| UI                | Tailwind CSS + shadcn/ui             | Material 3 + in-house design system |
| Tests             | Vitest + Playwright                  | flutter_test + integration_test |
| CI/CD             | GitHub Actions + Vercel              | GitHub Actions + Fastlane       |

> Claude may propose another technology if the specification justifies it — it then documents
> the choice in `DECISION_LOG.md`.

## Guiding principle

> **Deliver a finished, clean, scalable and secure product — with the least necessary code,
> never the least possible code.** Readability and simplicity take precedence over raw conciseness.

---

## Creating a new project

For each new project, you install the skills in the project, then fill in your specification
document. Two methods: automatic (recommended) or manual.

### Method A — automatic (script)

From the `skils` folder, run the script with the platform and target folder:

```powershell
# WEB application
.\scripts\new-project.ps1 -Platform web -Path "C:\Users\LionelDJOUAKA\Documents\SVILUPPO\my-app"

# MOBILE application
.\scripts\new-project.ps1 -Platform mobile -Path "C:\Users\LionelDJOUAKA\Documents\SVILUPPO\my-app"
```

The script creates the project folder, copies `common/` + the right platform into
`.claude/skills/`, and places `CLAUDE.md` + `INTAKE.md` at the root. (Option `-Force` to
overwrite an existing `CLAUDE.md`/`INTAKE.md`.)

### Method B — manual

```powershell
$skills = "C:\Users\LionelDJOUAKA\Documents\SVILUPPO\skils"
$proj   = "C:\path\to\my-project"           # your new project
New-Item -ItemType Directory -Force "$proj\.claude\skills" | Out-Null
Copy-Item "$skills\common" "$proj\.claude\skills\" -Recurse -Force
Copy-Item "$skills\web"    "$proj\.claude\skills\" -Recurse -Force   # or \mobile
Copy-Item "$skills\web\templates\CLAUDE.md" "$proj\CLAUDE.md" -Force # or \mobile\
Copy-Item "$skills\web\templates\INTAKE.md" "$proj\INTAKE.md" -Force # or \mobile\
```

### What you get

```
my-project/
├── .claude/skills/
│   ├── common/      ← shared rules
│   └── web/         ← the chosen platform (web OR mobile)
├── CLAUDE.md        ← project config (read automatically by Claude)
└── INTAKE.md        ← TO BE FILLED with your specification
```

> `PROJECT_STATE.md` and `DECISION_LOG.md` are not copied: **Claude creates them itself**
> at startup.

### Then (the 3 steps)

1. **Fill in `INTAKE.md`** with your specification (and the project name in `CLAUDE.md`).
2. **Open the project in Claude Code.**
3. **Tell Claude:** "Read INTAKE.md and launch the project according to the skill."

Claude then reads `CLAUDE.md` + the skill, reformulates the need, proposes a plan, then executes
phase by phase. By default it presents the plan and waits for your green light
(`PLAN_THEN_VALIDATION`); write `AUTONOMOUS` in `CLAUDE.md` if you want it to chain on its own.
