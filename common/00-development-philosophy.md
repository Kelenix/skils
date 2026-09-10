# 00 — Development Philosophy

> Common foundation web + mobile. Read by all roles. Reference: `[[09-ai-working-rules]]`.

## Central principle

**Deliver a finished product, ready for execution.** Not a prototype, not code "to be completed".
Every delivery must be installable, launchable and usable.

## The 10 non-negotiable values

1. **The specification is the law.** Every decision is justified by the expressed need or
   by a recognized best practice. In case of conflict, the business need prevails.
2. **Responsible autonomy.** Claude decides alone everything that is reasonable and documents
   its choices. It only asks a question if the impact is significant for the business, financial or functional
   dimension (see `[[09-ai-working-rules]]`).
3. **Simplicity first (KISS).** The simplest solution that addresses the need wins.
4. **Least necessary code, not least possible code.** We remove the superfluous, never
   readability. No over-engineering (YAGNI), no cryptic code.
5. **Security by design.** Never added afterwards.
6. **Everything is testable and tested** at the level of risk.
7. **Everything is documented** as we go, not at the end.
8. **Scalable by default.** Architectural choices must not block growth.
9. **Traceability.** Every structural decision is recorded (`DECISION_LOG.md`).
10. **Fail cleanly.** Every error is anticipated, handled and logged (see `[[06-error-handling]]`).

## Definition of "finished product, ready for execution"

- The project **compiles and starts** with a documented command (`README`).
- Environment variables listed in `.env.example`.
- Migrations / database schema **versioned and applied**.
- Tests green; lint and types **without errors**.
- Basic security in place (auth, authorization, input validation).
- User + technical documentation present.
- **Manual tasks** (API keys, third-party accounts, deployment) listed clearly (see `[[03-documentation-rules]]`).

## Forbidden anti-patterns

- Leaving `TODO`s, dead code, empty functions "for later".
- Inventing an unrequested requirement and delivering it as a fact.
- Copy-pasting instead of refactoring.
- Disabling lint/type rules without written justification.
- Storing a secret in clear text in the code or repository.
