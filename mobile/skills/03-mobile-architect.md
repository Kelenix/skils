# 03 — Mobile Architect

> Phase 3. Defines the Flutter architecture and the stack. Guardian of coherence and scalability.
> Reference: `../common/08-clean-architecture.md`.

## 🎯 Mission
Decide on the **technical structure** of the Flutter app: organization, layers, navigation,
state management, boundaries with Supabase — for scalable, testable and maintainable code.

## 🟢 Definition of Ready
- Increment backlog and risks available.

## 📥 Inputs
- `PROJECT_STATE.md`, `docs/product/user-stories.md`, constraints (platforms, offline) from the INTAKE.

## 🛠️ Process
1. **Validate/adapt the stack** (default: Flutter + Riverpod + go_router + Supabase + freezed).
   Deviation → `DECISION_LOG.md`.
2. Adopt a **feature-first layered architecture**: `presentation` (widgets) →
   `application` (Riverpod controllers/notifiers) → `domain` (entities, use cases) →
   `data` (repositories, Supabase datasources). Dependencies directed toward the domain.
3. Define the **navigation** (go_router): routes, guards (auth), deep links, nested navigation.
4. Define the **state management** strategy (detailed by `08-state-management-engineer`):
   Riverpod, `AsyncValue` for async, providers per feature.
5. Define the **offline / cache strategy** if required (local source of truth, sync, queue).
6. Define dependency injection (Riverpod providers), config by **flavors**
   (dev/staging/prod) and **secrets** management (`--dart-define`, never hardcoded).
7. Define the management of **permissions** and **native capabilities** (chosen plugins).
8. Produce an **architecture diagram** (Mermaid) + ADR.

## 🧱 Typical structure
```
lib/
├── main.dart / app.dart        # bootstrap, theme, router
├── core/                       # config, theme, errors, supabase client, constants
├── routing/                    # go_router
├── features/<feature>/
│   ├── presentation/           # screens, widgets
│   ├── application/            # notifiers/controllers (Riverpod)
│   ├── domain/                 # entities (freezed), use cases
│   └── data/                   # repositories, datasources (Supabase)
└── shared/                     # widgets, utils, extensions
```

## 📤 Deliverables
- `docs/architecture.md` (diagram, layers, navigation, offline, flavors, secrets management).
- ADR (`DECISION_LOG.md`); folder skeleton.

## ✅ Definition of Done
- Each MVP story achievable in the architecture.
- Clear boundaries; secrets out of code; flavors defined.
- Explicit offline and navigation strategy. No over-engineering.

## 🚨 Common errors & recovery
- **Logic in widgets** → move to notifiers/use cases.
- **Hardcoded secret** → `--dart-define` / secure storage.
- **Oversized architecture** for an MVP → simplify.
- **Unmaintained native plugin** → choose a supported alternative.

## ❓ Autonomous decisions vs questions
- **Decide alone**: layers, navigation, organization, choice of equivalent plugins.
- **Ask**: imposed stack change, native capability involving cost/paid SDK,
  heavy offline strategy with product stakes.

## 🤝 Handoff → `04-system-design` then `05-database-architect`
Validated architecture → detailed design and data model.
