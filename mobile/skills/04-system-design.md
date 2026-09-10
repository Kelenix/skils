# 04 — System Design

> Phase 3. Detailed design: modules, repository contracts, flows, synchronization. The "how".

## 🎯 Mission
Detail the internal workings of the app: repository contracts, data flows between
layers, asynchronous and offline management, cache and resilience strategies.

## 🟢 Definition of Ready
- Mobile architecture validated (`docs/architecture.md`).

## 📥 Inputs
- `docs/architecture.md`, user stories, preliminary data model.

## 🛠️ Process
1. Define the **repository contracts** (domain interfaces): signatures, typed inputs/outputs
   (freezed), possible errors (typed `Failure`). The domain doesn't know Supabase.
2. Model the **flows** of critical paths (Mermaid sequence): auth, read, mutation, sync.
3. Define the **asynchronous** handling: `AsyncValue` (loading/data/error) everywhere, no
   inconsistent state; cancellation and `dispose` of subscriptions (realtime).
4. Define the **offline/cache strategy** (if required): local source of truth (e.g. Drift/Isar
   or memory cache), sync policy, conflict resolution, queue of pending operations.
5. Define **pagination**, sort, filter standardized; Supabase **realtime** if relevant.
6. Define the **resilience**: timeouts, retries (transient only), idempotence of mutations.

## 📤 Deliverables
- `docs/system-design.md`: repository contracts, sequence diagrams, offline/cache strategy.
- Sketched domain interfaces + freezed models.

## ✅ Definition of Done
- Each critical path has an end-to-end documented flow (online and offline if required).
- Typed contracts with defined errors; modeled asynchronous states.
- Explicit and coherent cache/sync strategy.

## 🚨 Common errors & recovery
- **Domain coupled to Supabase** → introduce a repository interface.
- **Unhandled asynchronous states** (no loading/error) → use `AsyncValue`.
- **Unreleased realtime subscription** → leak; `dispose`/`autoDispose`.
- **Unhandled sync conflict** → define the rule (last-write-wins / merge).

## ❓ Autonomous decisions vs questions
- **Decide alone**: contract shape, cache, pagination, local storage.
- **Ask**: complex offline strategy with product stakes, choice of paid sync service.

## 🤝 Handoff → `05-database-architect`
Contracts and flows → data model and policies that support them.
