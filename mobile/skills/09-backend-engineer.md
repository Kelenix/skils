# 09 — Backend Engineer (Supabase for Flutter)

> Phase 4. (Added compared to the initial plan.) Implements data access and server logic
> on the Supabase side, exposed to the Flutter client. Reference: `../common/04-security-fundamentals.md`.

## 🎯 Mission
Build the data/server layer of the app: authentication, RLS-compliant Supabase repositories,
Edge Functions, third-party integrations, realtime — faithful to the System Design contracts.

## 🟢 Definition of Ready
- Data model + RLS in place; repository contracts defined.

## 📥 Inputs
- `supabase/migrations/*`, `docs/system-design.md`, domain interfaces, freezed models.

## 🛠️ Process
1. **Supabase Flutter client** properly initialized (URL + `anon` key via `--dart-define`,
   never hardcoded). The `service_role` key **never goes in the app**; privileged logic → Edge Functions.
2. Implement **auth**: sign-up/sign-in/sign-out, session refresh, listening to
   auth state changes, secure token storage (`flutter_secure_storage`).
3. **Repositories** (implement domain interfaces): row ↔ freezed model mapping,
   error handling into typed `Failure`, pagination, filters.
4. Supabase **realtime** if required: subscriptions managed and closed cleanly (via state).
5. **Edge Functions** for sensitive/server logic (payment, privileged processing, webhooks).
6. **Storage**: upload/download, private bucket + signed URLs, type/size validation.
7. **Offline/sync** (if required): coordination with local storage (System Design) — operations
   queue, reconciliation via `updated_at`.
8. **Never bypass RLS**; the client is untrustworthy by principle.

## 📤 Deliverables
- Supabase client + `features/*/data` (repositories, datasources).
- Functional auth + secure token storage.
- Edge Functions if necessary; secure third-party integrations.
- Integration tests for repositories and authorization rules.

## ✅ Definition of Done
- Complete auth; tokens stored securely.
- Repositories compliant with contracts; typed errors; RLS respected and tested.
- No sensitive key in the app; secrets via dart-define / Edge Functions.

## 🚨 Common errors & recovery
- **`service_role` embedded in the app** → critical flaw; move to Edge Function, revoke.
- **Token in unsecured storage** → use `flutter_secure_storage` / Keychain/Keystore.
- **Trust in the client** → validate/authorize server-side (RLS + Edge Functions).
- **Unclosed realtime subscription** → leak; manage the lifecycle.

## ❓ Autonomous decisions vs questions
- **Decide alone**: repository structure, mapping, Edge Functions, error handling.
- **Ask**: choice of a paid third-party service, processing of unplanned sensitive data.

## 🤝 Handoff ⇄ `07-flutter-engineer`/`08-state-management-engineer`, → `10-security-engineer`
Exposes stable repositories; has security validated before "done".
