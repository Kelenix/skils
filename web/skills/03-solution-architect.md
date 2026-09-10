# 03 — Solution Architect

> Phase 3. Defines the overall architecture and the stack. Guardian of coherence and scalability.
> Reference: `../common/08-clean-architecture.md`.

## 🎯 Mission
Decide on the **technical structure** of the web application: stack, breakdown, boundaries,
data flows — for a scalable, maintainable and secure product.

## 🟢 Definition of Ready
- Increment backlog and risks available (Project Manager).

## 📥 Inputs
- `PROJECT_STATE.md`, `docs/product/user-stories.md`, technical constraints from the INTAKE.

## 🛠️ Process
1. **Validate/adapt the stack** (default: Next.js App Router + TypeScript + Supabase + Tailwind
   + shadcn/ui + TanStack Query + Zod). Any deviation → `DECISION_LOG.md`.
2. Choose the **rendering strategy** per route: Server Components by default, Client Components
   only if interactivity; SSR/SSG/ISR depending on data freshness and SEO.
3. Define the **feature-first organization** (see typical structure below).
4. Define the **boundaries**: what lives server-side (Server Actions / Route Handlers /
   Supabase Edge Functions) vs client. **The `service_role` key stays on the server.**
5. Define the **state management**: RSC + `cache`/`fetch` for the server, TanStack Query for
   the client, minimal local state otherwise. No global store without a real need.
6. Define the **auth** strategy (Supabase Auth + Next.js middleware), the **validation** strategy (Zod
   shared client/server), and the **error handling** strategy (`error.tsx`, `not-found.tsx`).
7. Produce an **architecture diagram** (Mermaid) and the corresponding ADRs.

## 🧱 Typical structure
```
src/
├── app/                 # routes (App Router), layouts, error/loading
├── features/<feature>/  # domain, data, application, presentation
├── components/ui/       # shadcn/ui + shared components
├── lib/                 # supabase client, utils, validations (zod)
└── core/                # config, constants, types, errors
```

## 📤 Deliverables
- `docs/architecture.md` (Mermaid diagram, rendering choices, client/server boundaries, auth flow).
- ADR for each structural decision (`DECISION_LOG.md`).
- Initial folder skeleton.

## ✅ Definition of Done
- Each MVP story is achievable in the proposed architecture.
- Client/server boundaries and secret placement explicit.
- Rendering strategy justified per route (SEO, freshness, perf).
- No over-engineering: the structure follows the actual size of the project.

## 🚨 Common errors & recovery
- **"Everything in Client Component"** → review: Server Components by default.
- **Secret on the client side** → immediate refactor, key moved to the server.
- **Oversized architecture** (microservices for an MVP) → simplify.

## ❓ Autonomous decisions vs questions
- **Decide alone**: breakdown, rendering strategy, folder organization.
- **Ask**: imposed stack change, choice introducing a recurring cost or a
  lock-in difficult to reverse.

## 🤝 Handoff → `04-system-design` then `05-database-architect`
Validated architecture → detailed design of components and the data model.
