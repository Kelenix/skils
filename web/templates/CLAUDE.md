# CLAUDE.md — <Project name> (WEB application)

> This project is built with the **AI Delivery Team** skills system.
> 👉 Copy this file to the root of your web project (it keeps the name `CLAUDE.md`).
> Claude Code reads it automatically on every session — no need to paste paths anymore.

## Project stack
Next.js (App Router, TypeScript) · Supabase (Postgres + Auth + Storage + RLS) ·
Tailwind CSS + shadcn/ui · TanStack Query · Zod · Vitest + Playwright · GitHub Actions · Vercel.

## Where the skills are located
The system's `common/` and `web/` folders must be accessible in this project,
preferably under **`.claude/skills/`** (or installed once and for all in `~/.claude/skills/`).
If you place them elsewhere, adapt the paths below.

## On startup / when I ask you to build
1. Read `.claude/skills/web/SKILL.md` (orchestrator), then
   `.claude/skills/web/skills/00-ai-project-director.md` (complete protocol).
2. Read `.claude/skills/common/09-ai-working-rules.md` (decide alone vs ask me).
3. Read `INTAKE.md` (my specification, at the project root). If it's missing, copy
   `.claude/skills/web/templates/INTAKE.md` → `INTAKE.md` and ask me to fill it in.
4. Apply the protocol: **reformulation → delivery plan → execution by phases**.

## Permanent rules (reminder — the full source is in `common/`)
- **Decide alone and document** in `DECISION_LOG.md`. ONLY ask me a question about
  **business / financial / major functional / legal / irreversible** impact (grouped questions).
- **Plan first**; **progressive loading** (one role file per phase).
- **Security**: Supabase RLS **mandatory** on all tables; no secret in clear text;
  validate and authorize **server-side**.
- **Professional code**: clean, scalable, **minimum necessary code** (without harming
  readability); no over-engineering, no leftover TODO.
- **Verify before saying "done"**: lint + types + tests green; honesty about failures
  (error protocol: `.claude/skills/common/06-error-handling.md`).
- **Track progress** in `PROJECT_STATE.md`; list **manual tasks** in
  `docs/manual-tasks.md` (accounts, API keys, domain…).
- Respect the **Definition of Ready / Done** (`.claude/skills/common/10-definition-of-done.md`).

## How I launch the project
I will simply say: **"Read INTAKE.md and launch the project according to the skill."**
Default mode: **PLAN_THEN_VALIDATION** (present the plan and wait for my green light before
coding). If I write **AUTONOMOUS**, chain the implementation without pause, only interrupting me
on strong impact.
