# 03 — Documentation Rules

> Document as we go, never at the end. Lead role: `documentation-engineer`.

## Documents always produced

1. **`README.md`** — presentation, prerequisites, installation, launch, scripts, structure.
2. **`.env.example`** — all environment variables, commented, with no secret values.
3. **`docs/architecture.md`** — overview, diagrams, technical choices.
4. **`docs/data-model.md`** — entities, relationships, access rules (RLS).
5. **`DECISION_LOG.md`** — structural decisions (light ADR: context → decision → consequences).
6. **`docs/manual-tasks.md`** — ⭐ tasks that the **user** must do manually.
7. **`CHANGELOG.md`** — version history (see `[[07-git-workflow]]`).

## ⭐ User manual tasks (critical)

Everything Claude **cannot** do automatically is listed in `docs/manual-tasks.md`,
in a **clean, structured way understandable by a non-expert**:

```markdown
## Task: Create the Supabase project
- **Why**: hosts the database and authentication.
- **When**: before the first launch.
- **Steps**:
  1. Go to https://supabase.com → New Project.
  2. Copy the URL and `anon` key into `.env` (variables `SUPABASE_URL`, `SUPABASE_ANON_KEY`).
- **Cost**: free up to X; beyond that, see pricing.
- **Verification**: `npm run dev` starts without a connection error.
```

Each manual task indicates: **why, when, numbered steps, possible cost, how to verify**.

## Documentation style

- Concise and action-oriented. No decorative paragraphs.
- Every command is **copy-paste-able** and tested.
- Every public function / API has a documented signature (JSDoc / DartDoc) **only**
  if the intent is not obvious from the name.
- Screenshots/diagrams in ASCII or Mermaid when it clarifies.

## Golden rule

> If a new developer (or the user) cannot launch and understand the project by
> reading the docs alone, the docs are incomplete.
