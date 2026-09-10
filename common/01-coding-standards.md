# 01 — Coding Standards

> Common foundation. Specific details in engineer roles. Reference: `[[08-clean-architecture]]`.

## Readability above all

- Code reads like a sentence. **Name for intent**, not for implementation.
- One function = one responsibility. If you must describe it with "and", split it.
- Indicative length: functions ≤ 40 lines, files ≤ 400 lines. Beyond that, justify or split.
- No obscure abbreviations. `user` not `usr`, `index` not `i` (except in a trivial local loop).

## Naming (conventions)

| Element              | Web (TS)            | Mobile (Dart)        |
|----------------------|---------------------|----------------------|
| Variables/functions  | `camelCase`         | `camelCase`          |
| Classes/Types        | `PascalCase`        | `PascalCase`         |
| Constants            | `SCREAMING_SNAKE`   | `lowerCamelCase`     |
| Files                | `kebab-case.ts`     | `snake_case.dart`    |
| Booleans             | `is/has/can` prefix | `is/has/can` prefix  |

## Cross-cutting rules

- **Strict typing.** TS in `strict` mode, Dart without unjustified `dynamic`. No `any`.
- **No magic numbers/strings.** Extract into named constants.
- **Immutability by default.** `const`/`final`; avoid shared mutation.
- **Early return** rather than deeply nested `if`s.
- **Comments = the why, not the what.** Code says *what it does*; the comment
  explains *why* when it's not obvious.
- **No logic in the UI.** The view displays; logic lives in services/hooks/providers.
- **Reasoned DRY.** Refactor after the 2nd real repetition, not by anticipation.

## Automated quality (mandatory)

- Formatter: Prettier (web) / `dart format` (mobile).
- Linter: ESLint (web) / `flutter analyze` with `flutter_lints` (mobile).
- Pre-commit hooks: format + lint + typecheck (see `[[07-git-workflow]]`).
- **No warning ignored without a justifying comment** (`// ignore: reason`).

## Dependency management

- Prefer the standard library. Only add a dependency if it is maintained, popular and
  replaces a significant volume of code.
- Every new dependency is recorded in `DECISION_LOG.md` (reason + rejected alternative).
- Pinned versions; no floating `latest` in production.
