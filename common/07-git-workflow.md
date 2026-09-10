# 07 — Git Workflow

> Clean and readable history. Lead role: `release-manager` / DevOps.

## Branches

- `main`: always deployable. Never a direct commit.
- `develop` (optional on small projects): integration.
- `feat/<topic>`, `fix/<topic>`, `chore/<topic>`, `docs/<topic>`: short-lived working branches.

## Commits — Conventional Commits

```
type(scope): imperative summary, ≤ 72 characters

Optional body: the WHY of the change.
```

Types: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`, `perf`, `build`, `ci`.

- **One commit = one coherent change.** No catch-all commit.
- The message describes the intent, not the diff.
- No secret, no generated file (`/build`, `/.next`, `node_modules`) in commits.

## Pull Requests

- Small, focused, with description: context, what changes, how to test.
- Green CI mandatory (tests + lint + typecheck + build).
- At least one review (`code-reviewer`) before merge.
- Merge using **squash** by default to keep a linear and readable history.

## Versioned governance files

- `.gitignore` adapted (web / Flutter).
- `.github/workflows/`: CI/CD pipelines.
- `CHANGELOG.md` updated on every release (**SemVer** versioning: MAJOR.MINOR.PATCH).
- `.github/PULL_REQUEST_TEMPLATE.md` if the project grows.

## Git security rules

- Enable `main` protection (no force-push, mandatory PR) — user manual task
  if needed (see `docs/manual-tasks.md`).
- If a secret has leaked into history: **revoke it immediately**, then clean up
  history. Never just delete it in a subsequent commit.

## Hooks (automatic quality)

- `pre-commit`: format + lint + typecheck.
- `pre-push` (or CI): tests.
- Hooks are never bypassed (`--no-verify`) without explicit agreement.
