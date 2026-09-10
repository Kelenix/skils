# 04 — Security Fundamentals

> Security by design. Deepened in `security-engineer`. To be applied by ALL roles.

## Basic rules (always)

1. **Never trust inputs.** Validate and sanitize on the server **and** client.
   Validation as close as possible to the boundary (Zod schemas / Dart validators).
2. **No secret in the code or repository.** Everything goes through environment variables.
   `.env` is in `.gitignore`; only `.env.example` is versioned.
3. **Principle of least privilege.** Each key, role, table has only the strictly
   necessary rights.
4. **Authentication ≠ Authorization.** Check identity *and* access rights for every
   sensitive resource, server-side.
5. **Encryption in transit (HTTPS/TLS) mandatory.** Sensitive data encrypted at rest.
6. **Silent error messages.** Never expose stack trace, SQL query or internal detail
   to the end user (see `[[06-error-handling]]`).

## OWASP — minimum checks

- **Injection** (SQL, NoSQL, commands) → parameterized queries / ORM, never concatenation.
- **XSS** → escaping by default, no `dangerouslySetInnerHTML` / unsanitized raw HTML.
- **Broken access control** → access control at the data level (Supabase RLS), not just UI.
- **CSRF** → tokens / SameSite cookies on mutations.
- **Weak auth** → hashed passwords (bcrypt/argon2 via the provider), MFA if relevant,
  expirable sessions.
- **Vulnerable dependencies** → regular audit (`npm audit`, `dart pub outdated`).
- **Misconfiguration** → security headers (CSP, HSTS), no debug mode in prod.

## Supabase-specific (web + mobile)

- **Row Level Security (RLS) ENABLED on ALL tables**, without exception. A table without
  a policy = access denied by default. This is the project's #1 security point.
- The `service_role` key **never** leaves the server / edge functions. The client only has
  the `anon` key.
- Policies written and **tested** (a user only reads/modifies their own data).

## Personal data (GDPR / privacy)

- Collect the minimum. Document which data, why, retention period.
- Plan for deletion/export of user data if the nature of the product requires it.
- No logging of sensitive data (passwords, tokens, PII) in clear text.

## Stop rule

> Any feature touching auth, payment, personal data or uploaded files
> **must** go through the `security-engineer` checklist before being marked "done".
