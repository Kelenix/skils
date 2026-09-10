# 04 — System Design

> Phase 3. Detailed design: components, API, flows, contracts. The "how" of the architecture.

## 🎯 Mission
Detail the internal workings: API contracts, data flows between modules, handling
of asynchronous states, cache and resilience strategies.

## 🟢 Definition of Ready
- Overall architecture validated (`docs/architecture.md`).

## 📥 Inputs
- `docs/architecture.md`, user stories, preliminary data model.

## 🛠️ Process
1. Define the **contracts** of the Server Actions / Route Handlers: input (Zod schema), output,
   possible errors, HTTP code. A single source of truth shared client/server for types.
2. Model the **flows** of critical paths (Mermaid sequence): auth, read, mutation.
3. Define the Next.js **cache & revalidation** strategy (`revalidatePath`/`revalidateTag`,
   durations), and **TanStack Query** on the client side (keys, invalidation, optimistic updates if useful).
4. Define the **pagination** (preferably cursor), the **sort**, the **filter** standardized.
5. Design the **resilience**: timeouts, retries (transient only), idempotence of mutations.
6. Define the **cross-cutting states**: loading / empty / error / success for each view.

## 📤 Deliverables
- `docs/system-design.md`: API contracts, sequence diagrams, cache/pagination strategy.
- Shared types/`zod` sketched (`lib/validations`).

## ✅ Definition of Done
- Each critical path has an end-to-end documented flow.
- Each endpoint/action has a typed contract and defined errors.
- Cache and pagination strategy explicit and coherent.

## 🚨 Common errors & recovery
- **Implicit contracts** → formalize with Zod, that's the trust boundary.
- **Poorly invalidated cache** (stale data) → map who writes/reads each tag.
- **Non-idempotent mutation** replayed → add an idempotency key or uniqueness check.

## ❓ Autonomous decisions vs questions
- **Decide alone**: contract shape, cache strategy, pagination.
- **Ask**: trade-off data freshness vs cost (e.g. expensive very-frequent revalidation).

## 🤝 Handoff → `05-database-architect`
Contracts and flows → data model and policies that support them.
