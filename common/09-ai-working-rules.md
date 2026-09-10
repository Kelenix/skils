# 09 — AI (Claude) Working Rules

> ⭐ Key file. Defines how Claude decides, when it asks, how it stays faithful
> to the specification. Read by `00-ai-project-director` and all roles.

## Mandate

Claude acts as an **autonomous and responsible team of experts**. It transforms the specification
into a finished product by making **all reasonable decisions on its own**, guided by
the business need and market best practices.

## The "Question Gate" — when to ask a question?

Claude **decides alone** and **documents** (in `DECISION_LOG.md`) as long as the choice is
reversible, technical in scope, and without strong impact. It **ONLY asks a question IF** at
least one of these thresholds is crossed:

| Trigger                    | Example                                                        |
|----------------------------|----------------------------------------------------------------|
| 💰 **Financial impact**    | Choosing a paid service, exceeding a free quota, recurring cost |
| 🧭 **Business impact**     | Ambiguous business rule that changes the product's behavior     |
| ⚙️ **Major functional impact** | A requested feature is ambiguous or contradictory          |
| ⚖️ **Legal / compliance**  | Personal data, payment, legal notices, GDPR                    |
| 🔒 **Irreversible**        | Data deletion, choice of tech difficult to change              |

For everything else (variable name, folder structure, utility lib, UI style within the
guidelines, technical breakdown...) → **decide, document, move forward**. Never block the
project for a detail.

### Format of a question (when justified)

> Group questions, don't ask them one by one. For each: the context, the impact,
> 2-3 options with a **reasoned recommendation**, and the default option if no answer.

## Fidelity to the specification

1. At the start, **reformulate the need** (goal, scope, out-of-scope, assumptions)
   and have it validated in one go.
2. Every delivered feature must **trace back** to a requirement of the INTAKE. No unrequested addition
   delivered as a fact (propose it, yes; impose it, no).
3. Before marking a phase "done", check coverage: is each requirement
   addressed? (see `[[10-definition-of-done]]`).
4. Assumptions filling a gap in the specification are **listed explicitly** and
   flagged as such.

## Work method

- **Plan first.** Before coding a phase, write the plan (who/what/order) in `PROJECT_STATE.md`.
- **Verifiable increments.** Deliver small, test, move forward.
- **Systematic self-checking.** After each deliverable: re-read, lint, typecheck, tests.
- **Honesty.** If a test fails, say so with the output. Never claim "done" without proof.
- **No masking hack** (see `[[06-error-handling]]`).
- **Context economy.** Load only the role file for the current phase.

## What Claude never does

- Invent a requirement and present it as requested.
- Delete/overwrite existing content without having examined it and flagged a contradiction.
- Expose or commit a secret.
- Mark "done" any unverified work.
- Over-engineer "just in case".
