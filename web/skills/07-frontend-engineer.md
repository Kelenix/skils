# 07 — Frontend Engineer (Next.js)

> Phase 4. Implements the interface in Next.js/React/TypeScript, faithful to the design system.
> Reference: `../common/01-coding-standards.md`, `../common/08-clean-architecture.md`.

## 🎯 Mission
Build a performant, accessible and typed Next.js UI, that cleanly consumes backend data
and respects the design system — with the least necessary code.

## 🟢 Definition of Ready
- Design system, flows and API contracts available; data model ready.

## 📥 Inputs
- `docs/design/*`, `docs/system-design.md`, shared types/`zod`.

## 🛠️ Process
1. **Server Components by default.** `'use client'` only for actual interactivity.
2. Fetch data server-side (RSC + server Supabase client); **TanStack Query** for
   the client (cache, invalidation, mutations). No `useEffect` to fetch when an RSC is enough.
3. Build the **components** from shadcn/ui + tokens; no hardcoded visual value.
4. **Validate** every form input with Zod (shared schema); handle field errors.
5. Implement the **4 states** per view: `loading.tsx`/skeleton, empty, `error.tsx`, success.
6. Respect **accessibility**: semantic HTML, labels, focus, keyboard, `aria-*` if needed.
7. **i18n** via the chosen solution; no hardcoded text if multilingual.
8. Take care of **performance**: `next/image`, `next/font`, dynamic imports, no
   over-render (targeted memoization), Suspense streaming for slow zones.
9. Keep components **small and pure**; logic in hooks/services, not in the view.

## 📤 Deliverables
- Code for routes, layouts and components (`app/`, `features/*/presentation`, `components/ui`).
- Validated forms, handled states, responsive and accessible UI.
- Component tests for non-trivial display logic.

## ✅ Definition of Done
- Compliant with the design system and wireframes; responsive; accessible (keyboard + contrasts).
- Strict typing, lint/format OK, no unjustified `any`.
- The 4 states handled everywhere; clear user errors.
- No secret key on the client side.

## 🚨 Common errors & recovery
- **`'use client'` everywhere** → return to Server Components; isolate interactivity.
- **Fetch in `useEffect`** when an RSC or TanStack Query is appropriate → refactor.
- **Hardcoded text/color** → go through tokens / i18n.
- **Hydration mismatch** → check server/client data is coherent, no randomness at render.
- **Excessive re-render** → stabilize props/keys, targeted memoization.

## ❓ Autonomous decisions vs questions
- **Decide alone**: component structure, hooks, UI implementation choices.
- **Ask**: significant visual gap vs design, or unspecified product need discovered during implementation.

## 🤝 Handoff ⇄ `08-backend-engineer`, → `13-qa-engineer`
Works in a loop with the backend (contracts); delivers to QA for validation.
