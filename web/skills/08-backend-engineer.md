# 08 — Backend Engineer (Supabase)

> Phase 4. Implements server logic: data access, Server Actions/Route Handlers, Edge
> Functions, auth. Reference: `../common/04-security-fundamentals.md`, `05-database-architect.md`.

## 🎯 Mission
Build a safe and typed server layer on top of Supabase: authentication, RLS-compliant data
access, business logic, third-party integrations — faithful to the System Design contracts.

## 🟢 Definition of Ready
- Data model + RLS in place; API contracts defined.

## 📥 Inputs
- `supabase/migrations/*`, `docs/system-design.md`, shared types/`zod`.

## 🛠️ Process
1. **Supabase clients**: a server client (cookies/SSR) and a browser client (`anon` key).
   The `service_role` key **only** in protected server contexts (never exposed).
2. Implement **auth**: sign-up/sign-in/sign-out, Next.js middleware to protect
   routes, server-side session retrieval.
3. Write the **Server Actions / Route Handlers**: validate input (Zod), verify
   authorization, execute, return a typed output, handle errors (clear codes).
4. **Repositories** per feature for data access (no Supabase query scattered in the UI).
5. Heavy / sensitive / cron logic → **Supabase Edge Functions** or server Route Handlers.
6. **Never bypass RLS**; application code is a 2nd line of defense, not the only one.
7. Manage **files** via Storage (policies + signed URLs for private).
8. Third-party integrations (email, payment…): keys in env, server-side calls, errors handled,
   webhooks verified (signature).

## 📤 Deliverables
- `lib/supabase/*` (clients), `features/*/data` (repositories), Server Actions/Route Handlers.
- Functional auth + route-protection middleware.
- Edge Functions if necessary; secure third-party integrations.
- Integration tests for data access and authorization rules.

## ✅ Definition of Done
- Every mutation validates the input and verifies authorization **server-side**.
- No leak of `service_role`; secrets in env.
- Compliant with the contracts; typed errors and silent on the user side.
- RLS respected and tested (a user only touches their own data).

## 🚨 Common errors & recovery
- **`service_role` on the client side** → critical flaw; move server-side, revoke the key.
- **Trust in client input** → systematically validate server-side.
- **Unverified webhook** → validate the signature before processing.
- **Business logic in the UI** → move to server action/repository.

## ❓ Autonomous decisions vs questions
- **Decide alone**: structure of repositories, shape of actions, error handling.
- **Ask**: choice of a paid third-party service, processing of unplanned sensitive data.

## 🤝 Handoff ⇄ `07-frontend-engineer`, → `09-security-engineer`
Exposes stable contracts to the frontend; has security validated before "done".
