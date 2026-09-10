# 05 — Testing Rules

> Test to the level of risk. Lead role: `qa-engineer`. Reference: `[[10-definition-of-done]]`.

## Testing pyramid

```
        /\        E2E (few, critical paths)
       /  \       Integration (API, database, navigation)
      /____\      Unit (many, business logic)
```

- **Unit**: pure logic, service functions, validations, calculations. Fast, isolated.
- **Integration**: interaction between layers (API ↔ DB, repository ↔ Supabase, navigation).
- **E2E**: critical user paths only (sign-up, payment, key action).

## What to test first (by risk)

1. Business logic and calculation rules.
2. Security: access control, RLS policies, input validation.
3. Critical paths (those whose failure costs money or blocks the user).
4. Edge cases and errors (empty inputs, null, network down, denied permissions).

## What we don't test

- Third-party code (framework, lib) — we test *our* usage, not the lib.
- Trivial getters/setters with no logic.

## Test quality rules

- One test = one behavior. Explicit name: `it('refuses access if not authenticated')`.
- **AAA** pattern: Arrange / Act / Assert.
- **Deterministic** tests (no dependency on the real clock, on unmocked network, on order).
- Test data via factories, never opaque copy-pasted fixtures.
- A failing test must clearly point to the cause.

## Coverage

- Target: **significant coverage of business logic and security paths**, not
  an overall percentage inflated by trivial code.
- Indicator, not objective: do not write empty tests to reach a number.

## Continuous integration

- All tests run in CI on every PR (see `[[07-git-workflow]]`).
- A merge is blocked if tests, lint or typecheck fail.
- Every fixed bug first receives a **non-regression test** that reproduces the bug.
