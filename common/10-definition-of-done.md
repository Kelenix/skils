# 10 — Definition of Ready & Definition of Done

> The entry and exit gates of each increment. Guarantees that we don't start in
> the dark and that we don't deliver halfway.

## Definition of Ready (DoR) — before starting an increment

An increment is "ready" only if:

- [ ] It traces back to a requirement of the INTAKE.
- [ ] The acceptance criteria are written (Given/When/Then).
- [ ] Dependencies (data, design, manual tasks) are identified and available.
- [ ] Necessary structural decisions are made or the question is asked.
- [ ] The scope is small enough to be delivered and tested in one block.

## Definition of Done (DoD) — before marking "finished"

### Functional
- [ ] All acceptance criteria pass.
- [ ] UI states handled: loading / empty / error / success.
- [ ] Edge cases and errors handled (see `[[06-error-handling]]`).

### Code quality
- [ ] Lint, format and typecheck **without unjustified errors or warnings**.
- [ ] No dead code, no orphan `TODO`, no secret.
- [ ] Complies with `[[01-coding-standards]]` and `[[08-clean-architecture]]`.

### Tests
- [ ] Business logic and security paths tested (see `[[05-testing-rules]]`).
- [ ] Tests green locally **and** in CI.

### Security
- [ ] Inputs validated; authorization checked server-side.
- [ ] RLS active and tested if the data passes through Supabase (see `[[04-security-fundamentals]]`).

### Documentation
- [ ] README / docs updated.
- [ ] `.env.example` up to date.
- [ ] New manual tasks added to `docs/manual-tasks.md`.
- [ ] Decisions recorded in `DECISION_LOG.md`.

### Delivery
- [ ] The app **starts and runs** with the documented command.
- [ ] `PROJECT_STATE.md` updated (phase, done, remaining).

## Definition of Done — for the WHOLE PROJECT

- [ ] Every requirement of the INTAKE is covered (or explicitly deferred and tracked).
- [ ] Production build succeeds; CI/CD pipeline green.
- [ ] Final security review passed.
- [ ] Complete documentation: a third party can install, launch and understand the product.
- [ ] All user manual tasks are listed and clear.

> As long as a box is not checked, the work is **not** done. No "almost finished".
