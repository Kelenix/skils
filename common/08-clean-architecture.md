# 08 — Clean & Scalable Architecture

> How to organize code so that it remains understandable and evolvable. Reference: `[[01-coding-standards]]`.

## Goal

**Scalable** code: a feature can be added without breaking everything, and a new
developer finds their way in minutes, not days.

## Structural principles

- **Separation of concerns.** UI / business logic / data access are distinct.
- **Dependencies directed inward.** The business does not depend on the UI or the database;
  the opposite is true. We depend on abstractions, not concrete implementations.
- **Feature-first.** Organize by feature (domain) rather than by technical type.
- **One source of truth** per data point. No duplicated and desynchronized state.

## Layers (common vocabulary)

| Layer          | Responsibility                                   |
|----------------|--------------------------------------------------|
| Presentation   | Display, interactions, visual states             |
| Application    | Use cases, orchestration, sequencing rules       |
| Domain         | Entities and pure business rules (no framework)  |
| Infrastructure | Data access (Supabase), network, storage, third parties |

> On a small project, we don't invent 4 empty folders: we apply the **spirit** (separate
> business and data access) without over-structuring. The complexity of the architecture follows the
> complexity of the need (see `[[00-development-philosophy]]`: no over-engineering).

## Organization by feature (generic example)

```
src/
├── features/
│   └── <feature>/
│       ├── domain/         # entities, business rules
│       ├── data/           # repositories, Supabase access
│       ├── application/    # use cases, services
│       └── presentation/   # UI (components / widgets)
├── shared/                 # utilities, types, reusable UI
└── core/                   # config, Supabase client, errors, constants
```

## Anti-debt rules

- No circular dependency between features.
- `shared` does not depend on any feature.
- A business function never knows the display detail or the URL of an API.
- Refactor as soon as a real duplication appears (rule of 3), without waiting "for later".

## Scalability

- Pagination by default on any list that can grow.
- No N+1 queries; load what is displayed, lazily the rest.
- Extension points planned where the need will likely evolve — without building for
  hypothetical needs (YAGNI).
