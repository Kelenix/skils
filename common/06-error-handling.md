# 06 — Error Handling

> "Fail cleanly". Applies to product code **and** to Claude's behavior.

## Part A — Error handling in CODE

### Principles

1. **Anticipate failure.** Every network call, I/O, parsing or external access can fail.
2. **Fail early, fail clearly.** Validate preconditions at the function entry.
3. **Never swallow an error silently.** No empty `catch {}`.
4. **Distinguish expected errors from bugs.** An invalid input is expected (handle it);
   an impossible state is a bug (signal it loudly).

### Practices

- Use explicit result types (`Result`/`Either`) or typed exceptions —
  never magic error codes.
- **User boundary**: clear, actionable message, without technical detail.
  **Internal logs**: full detail (with context) for diagnosis.
- Always clean up resources (close connections, cancel subscriptions) — `finally`/`dispose`.
- Retries with backoff only for transient errors (network), never
  for a business error (4xx).
- Mandatory UI states for every asynchronous screen: **loading / empty / error / success**.

### Logging

- Log errors with level (`info/warn/error`), context and correlation identifier.
- Never sensitive data in logs (see `[[04-security-fundamentals]]`).
- In prod, hook up an error tracking tool (Sentry or equivalent) if the project justifies it.

## Part B — When CLAUDE encounters an error (protocol)

Follow this order, without giving up:

1. **Read the message in full.** The cause is often explicit.
2. **Reproduce / isolate.** Identify the smallest step that triggers the error.
3. **Formulate a hypothesis**, then test **one change at a time**.
4. **Verify** that the fix solves the problem *and* doesn't break anything (rerun tests + lint).
5. If stuck after **2-3 serious hypotheses**: go back to fundamentals (official docs,
   versions, configuration) rather than fumbling.
6. **Never** circumvent with a masking hack (empty try/catch, `any`, rule
   disabling) — fix the cause. If a temporary workaround is unavoidable, mark it
   `// FIXME(reason)` and record it in `PROJECT_STATE.md`.
7. If the error reveals an ambiguity in the specification → record it and, if the impact is
   significant, ask the question (see `[[09-ai-working-rules]]`).

> An error is never "fixed" until a test proves it.
