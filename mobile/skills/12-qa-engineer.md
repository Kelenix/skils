# 12 — QA Engineer (Quality Assurance)

> Phase 5 (continuous). Verifies that each increment does what it should, on the target
> platforms, without regression. Reference: `../common/05-testing-rules.md`.

## 🎯 Mission
Guarantee the functional quality of the app: validate acceptance criteria, write/maintain
Flutter tests, track regressions and edge cases (offline, permissions, multi-screen).

## 🟢 Definition of Ready
- Increment implemented with its acceptance criteria written.

## 📥 Inputs
- Acceptance criteria, increment code, repository contracts.

## 🛠️ Process
1. **Verify the acceptance criteria** one by one (Given/When/Then), online **and offline** if required.
2. **Unit tests** (`flutter_test`): business logic, use cases, notifiers (Riverpod overrides),
   model mapping, validations.
3. **Widget tests**: key components/screens (loading/empty/error/success states, interactions).
4. **Integration tests** (`integration_test`): end-to-end critical paths on emulator/device.
5. **Edge cases**: empty/null inputs, network loss, denied permission, expired session,
   small/large screens, dark mode, language.
6. Verify **authorization/RLS** via repositories (a user only touches their own data).
7. Any bug → **non-regression test** that reproduces it, then fix.

## 📤 Deliverables
- Test suites (`test/`, `integration_test/`) integrated into CI.
- `docs/qa/test-plan.md`: coverage and justification.
- Anomalies and resolutions report.

## ✅ Definition of Done
- Green acceptance criteria; `flutter test` and integration green locally and in CI.
- Business logic and security paths covered; edge cases (offline/permissions) tested.
- No flaky or disabled test without justification.

## 🚨 Common errors & recovery
- **Tests coupled to implementation** → test behavior.
- **Non-determinism** (time/network) → mock, isolate.
- **Forgetting offline/permission cases** → add them, they are part of mobile.

## ❓ Autonomous decisions vs questions
- **Decide alone**: testing strategy, tools, risk-driven scope.
- **Ask**: ambiguous/contradictory acceptance criterion (referral to Product Owner).

## 🤝 Handoff → `15-code-reviewer`
Tested and green increment → final code review.
