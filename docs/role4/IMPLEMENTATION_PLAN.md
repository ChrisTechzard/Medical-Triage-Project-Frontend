# Role 4 — Implementation Plan

**Status:** Proposal for review. Implementation must not begin until the
blockers in `INTEGRATION_GAPS.md` (B1, B2, B3) are resolved or explicitly
waived.

---

## 1. Constraints carried into the design

- No frontend exists, so no established frontend stack can be "followed";
  the choice must be agreed once, not duplicated.
- The backend README explicitly promises an "OpenAPI contract for the Flutter
  team", and Flutter 3.44.8 is installed on this machine.
- Role 4 spans patient mobile (prescription + QR), GP tablet/desktop
  (consultation workspace) and pharmacy/delivery web consoles.
- All clinical data is sensitive; tokens must not live in insecure storage,
  logs, URLs or analytics.
- The design system tokens and type scale are fixed by the mandate (§5).

## 2. Recommended architecture — Flutter, one app, role-based shells

**Decision:** a single Flutter codebase under `frontend/`, shipped as:

- Android/iOS for patients (prescription wallet, QR presentation),
- tablet/desktop (and web) builds for GP, pharmacy and delivery.

Why not Next.js/React: it would contradict the backend team's stated Flutter
intent and would create a second client architecture; Flutter covers mobile and
desktop from one codebase. If the product owner prefers a web-only console,
the same layered structure maps to React, but the choice must be made before
scaffolding. **This is decision D1 in `PROJECT_STATE.md`.**

### Layering

```
UI (screens/widgets)
  → Controller (Riverpod Notifier per feature)
    → Repository (typed domain operations)
      → ApiClient (Dio + interceptors + DTO mapping)
        → Backend (real HTTP only)
```

Rules:

- Screens never call `Dio` directly and never parse JSON.
- DTOs are handwritten from the OpenAPI schema at first, replaced by generated
  models once `openapi.json` is available (`openapi_generator` + build_runner).
- One `AppConfig` reads `--dart-define=API_BASE_URL`; no `localhost` string is
  allowed anywhere else.
- No mock repository ships in production. Test doubles live only in `test/`
  and are labelled synthetic.

### Proposed dependencies (not yet installed; requires approval)

| Purpose | Package |
|---|---|
| Routing | `go_router` |
| State | `flutter_riverpod` |
| HTTP | `dio` |
| Secure token storage | `flutter_secure_storage` |
| QR rendering (server token only) | `qr_flutter` |
| Date/number formatting | `intl` |
| Tests | `flutter_test`, `mocktail`, `integration_test` |

Fonts: bundle Plus Jakarta Sans and Inter as assets; do not fetch at runtime.

### Folder structure

```
frontend/
  pubspec.yaml
  analysis_options.yaml
  assets/fonts/…                      # Plus Jakarta Sans, Inter
  lib/
    main.dart
    app.dart                          # MaterialApp.router, theme, locale
    core/
      config/app_config.dart          # API base URL via dart-define
      theme/app_colors.dart           # exact mandate tokens
      theme/app_typography.dart
      theme/app_spacing.dart          # 4/8/12/16/24/32 scale
      theme/app_theme.dart            # ColorScheme + component themes
      router/app_router.dart
      router/role_guard.dart
      network/api_client.dart
      network/api_exception.dart      # safe, user-facing message mapping
      network/auth_interceptor.dart   # single-flight 401 refresh
      network/idempotency.dart        # only if backend supports it
      auth/auth_controller.dart
      auth/auth_repository.dart
      auth/session_store.dart         # secure storage for refresh token
      auth/user_role.dart
      widgets/app_button.dart
      widgets/app_text_field.dart
      widgets/app_card.dart
      widgets/status_chip.dart
      widgets/async_view.dart         # loading/empty/error/retry states
      widgets/confirm_dialog.dart
      widgets/unsaved_changes_guard.dart
      utils/formatters.dart
    features/
      auth/…                          # sign-in, session expiry
      gp_dashboard/…                  # modules A
      consultation/…                  # module B
      prescriptions/…                 # module C
      patient_prescriptions/…         # module D
      pharmacy/…                      # module E
      delivery/…                      # module F
  test/
    core/…                            # interceptor, config, formatters
    features/…                        # controller + widget tests
  integration_test/…                  # real-backend flows
```

## 3. Screen inventory (Role 4)

### Shared / shell
1. Sign in (role-aware redirect)
2. Session expired dialog → sign in
3. Not authorised (403) state
4. Network offline banner and retry surface
5. Profile / sign out
6. Responsive navigation shell: mobile bottom nav (≤5) for patient; side rail
   or top bar for GP/pharmacy desktop

### Module A — GP
7. GP dashboard: today's queue counts, triage-priority breakdown, active and
   upcoming consultations (all values from backend)
8. Consultation queue with status/priority/date filters and patient search
9. Consultation list: upcoming / active / completed
10. Patient case detail: demographics, status, triage result, history,
    allergies, current medications, prior consultations
11. Empty/error states for every list and detail view

### Module B — Consultation workspace
12. Workspace with patient context panel and section tabs (Summary, Intake,
    History, Notes, Prescription, Outcome)
13. Clinical notes editor with dirty-state guard, max length, explicit save
14. Diagnosis / outcome form (GP-authored only)
15. Follow-up instructions
16. Complete-consultation review dialog
17. Escalation control (only if backend supports it)
18. Video/chat panel: **unavailable placeholder** unless a real service is
    confirmed; no simulated calls or messages

### Module C — Prescription builder
19. Multi-medication builder (fields limited to backend contract)
20. Per-medication validation and allergy/current-medication reference panel
21. Prescription review + explicit clinician confirmation
22. Submit result with server identifier and server-confirmed status
23. Duplicate-submission guard (in-flight lock + idempotency if supported)

### Module D — Patient prescriptions
24. Prescription list with status
25. Prescription detail: medication, prescriber, pharmacy, expiry, status
26. Secure token view + QR rendered from the backend-provided token only
27. Pharmacy fulfilment information

### Module E — Pharmacy
28. Pharmacy dashboard: assigned/incoming prescriptions
29. Token entry / scan entry point
30. Verification result: valid / invalid / expired / already redeemed
31. Authorised prescription detail (minimum necessary disclosure)
32. Dispensing confirmation with server-confirmed status

### Module F — Delivery
33. Delivery order detail and status timeline from backend states
34. Pharmacy preparation and dispatch status
35. Rider details only when the backend authorises disclosure
36. ETA from backend only; live map only if a real tracking service exists
37. Completed / failed / cancelled delivery states

## 4. Phases and acceptance criteria

| Phase | Scope | Acceptance evidence |
|---|---|---|
| 1 | Scaffold, theme tokens, shared widgets, router, auth, role shells, API client | `flutter analyze` clean, widget tests for theme/guard/interceptor, login against real backend |
| 2 | GP dashboard, queue, case detail, consultation workspace shell | queue renders server data; unauthorised roles redirected; widget tests |
| 3 | Notes, diagnosis, outcome, completion; prescription builder | dirty-guard test; duplicate-submit test; server-confirmed IDs in UI |
| 4 | Patient prescription detail/token/QR; pharmacy dashboard/verify/dispense | invalid/expired/redeemed token tests; no client-side token generation |
| 5 | Delivery tracking states and polling | status timeline matches server enum; failure states tested |
| 6 | Security, accessibility, responsive sweep, automated tests | 320/768/1024/1440 checks, contrast audit, keyboard traversal, no sensitive logging |
| 7 | Documentation, feature matrix, handover, PR preparation | docs current; test evidence recorded; no push without approval |

## 5. Testing strategy

- Unit: config parsing, error mapping, formatters, refresh single-flight,
  idempotency guards.
- Widget: shared states (loading/empty/error), forms and validation, dirty
  guard, role guard, token result rendering.
- Integration (real backend only): sign-in per role, queue → case → notes →
  complete, prescription create → patient token → pharmacy claim/dispense,
  expired/invalid token rejection, delivery state rendering.
- Security checks: no medical data in `debugPrint`/logs, no tokens in URLs,
  refresh token only in secure storage, 403 surfaces for cross-role access.
- Commands to run each phase: `flutter analyze`, `flutter test`,
  `flutter build web` (and apk when relevant).

## 6. Explicitly out of scope for Role 4

Role 3 onboarding screens, Role 5 backend/auth, Role 6 schema/queue, Role 7 AI
triage logic, Role 8 wallet/payments, Role 9 token generation/pharmacy
matching/delivery backend, Role 10 infrastructure. Role 4 consumes their
contracts and reports gaps; it does not reimplement them.
