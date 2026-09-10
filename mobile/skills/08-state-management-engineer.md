# 08 — State Management Engineer (Riverpod)

> Phase 4. Designs and implements state management with Riverpod. Guardian of predictable,
> testable and performant state. Reference: `03-mobile-architect.md`.

## 🎯 Mission
Structure the application state with **Riverpod**: providers per feature, robust asynchronous,
clear separation between UI state and business logic — testable and without leaks.

> **Riverpod choice**: compile-safe, decoupled from `BuildContext`, testable and
> composable providers, good support for generated code. Recorded in `DECISION_LOG.md` (ADR-001).

## 🟢 Definition of Ready
- Architecture and repository contracts defined (System Design).

## 📥 Inputs
- `docs/system-design.md`, repository interfaces, freezed models.

## 🛠️ Process
1. **Map the state** per feature: what is local (UI), shared, or server.
2. Choose the **right provider**: `Provider` (dependencies/services), `NotifierProvider` /
   `AsyncNotifierProvider` (mutable / asynchronous state), `FutureProvider`/`StreamProvider`
   (simple read / realtime). Prefer **generated code** (`@riverpod`) for safety.
3. **Asynchronous via `AsyncValue`**: expose loading/data/error; handle typed errors (`Failure`).
4. **Dependency injection**: repositories/services provided by providers (overridable in tests).
5. **autoDispose** by default to release state; targeted `keepAlive` if necessary;
   `ref.onDispose` to close subscriptions/streams (realtime).
6. **Performance**: `select` to limit rebuilds, family for parameterization, avoid
   monolithic providers.
7. **Tests**: test each notifier by isolating dependencies via `overrides`.

## 📤 Deliverables
- Providers/notifiers per feature (`features/*/application`).
- Injection of repositories; offline/realtime management on the state side if required.
- Unit tests for notifiers (with overrides).

## ✅ Definition of Done
- Predictable state: any asynchronous operation goes through `AsyncValue`.
- No leak (released subscriptions, autoDispose); rebuilds under control.
- Notifiers tested in isolation; business logic out of widgets.

## 🚨 Common errors & recovery
- **State in `setState`** for shared state → migrate to a provider.
- **Unexposed async error** → carry it in `AsyncValue.error`.
- **Unclosed stream** → `ref.onDispose` / `autoDispose`.
- **Provider too large** → split, use `select`.

## ❓ Autonomous decisions vs questions
- **Decide alone**: type of provider, granularity, state structure.
- **Ask**: if a product need (e.g. complex offline sync) changes the underlying state model.

## 🤝 Handoff ⇄ `07-flutter-engineer`, `09-backend-engineer`
Provides clean state to the widgets; consumes the backend repositories.
