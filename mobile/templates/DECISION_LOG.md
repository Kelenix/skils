# Decision log (DECISION_LOG)

> Light ADR. Every structural decision made by Claude **autonomously** is recorded here:
> context → decision → rejected alternatives → consequences. Allows tracking and challenge.
> Format inspired by Architecture Decision Records. Most recent on top.

---

## ADR-001 — State management: Riverpod

- **Date**: <date>
- **Status**: Accepted
- **Decider**: Claude (role: mobile-architect / state-management-engineer)
- **Context**: Need for a testable, safe and scalable Flutter state management for the project.
- **Decision**: Use **Riverpod** by default.
- **Rejected alternatives**: Bloc (more verbose for an MVP), Provider alone (less safe at
  compile time), setState (does not scale), GetX (coupling and implicit magic).
- **Consequences**: State decoupled from `BuildContext`, testable providers, good support for generated
  code. Moderate learning curve accepted.
- **Impact**: technical (reversible with effort).

---

## ADR-000 — Recording template

- **Date**: <date>
- **Status**: Accepted
- **Context**: Establishes the decision format. To be copied for each new entry.
- **Decision**: Use this template for any decision impacting architecture,
  dependencies, security, cost or product behavior.
- **Consequences**: Full traceability; the user can revisit any choice.

---

<!-- Copy this block for each new decision:

## ADR-NNN — <short title>

- **Date**:
- **Status**: Proposed / Accepted / Replaced by ADR-XXX
- **Decider**: Claude (role: <e.g. mobile-architect>)
- **Context**:
- **Decision**:
- **Rejected alternatives**:
- **Consequences**:
- **Impact**: technical / financial / business / security (and level)

-->
