# Role 4 — Feature Matrix

**Legend:** ✅ Implemented & integrated (real backend) · 🟡 Implemented with mock/demo data (backend unavailable) · ⬜ Not started · ⛔ Blocked

**Current state (2026-12-19):** Role 4 frontend is implemented as a runnable Flutter demo with mock data. Real backend integration is blocked because backend source/OpenAPI/contracts are not present in the repository.

| # | Feature | Module | Status | Notes / Blocker |
|---|---|---|---|---|
| 1 | Role-aware sign-in and session expiry | Shared | 🟡 | Demo sign-in works; real auth/session expiry needs backend auth contract. |
| 2 | Role-based navigation (GP / pharmacy / patient) | Shared | 🟡 | Implemented with route guards and role shells. |
| 3 | Shared design tokens and UI primitives | Shared | 🟡 | Implemented (theme/components); not pixel-verified against missing design images. |
| 4 | GP overview dashboard | A | 🟡 | Mock metrics/lists rendered. |
| 5 | Assigned patient case list | A | 🟡 | Queue/list implemented (mock). |
| 6 | Consultation queue with triage priority | A | 🟡 | Priority ordering + status/priority filters. |
| 7 | Patient search/filter (authorised scope) | A | 🟡 | Search/filter in queue (mock). |
| 8 | Upcoming / active / completed consultations | A | 🟡 | Status views/filters implemented. |
| 9 | Patient case detail (history, allergies, medications) | A | 🟡 | In consultation workspace. |
| 10 | Consultation status display | A | 🟡 | Status chips shown across screens. |
| 11 | Consultation workspace shell | B | 🟡 | Implemented. |
| 12 | Symptom intake + triage results display | B | 🟡 | Displays triage summary/intake from mock data. |
| 13 | Clinical notes with unsaved-changes guard | B | 🟡 | Notes editor + dirty indicator + explicit save. |
| 14 | Diagnosis / outcome documentation | B | 🟡 | Implemented. |
| 15 | Follow-up instructions | B | 🟡 | Implemented. |
| 16 | Consultation completion | B | 🟡 | Completion action with confirmation (mock state). |
| 17 | Escalation controls | B | 🟡 | Escalation action (mock); real workflow needs backend. |
| 18 | Video consultation | B | ⛔/🟡 | Explicit "not connected" placeholder (no fake call). No backend/media service. |
| 19 | Chat | B | ⛔/🟡 | Explicit "not connected" placeholder (no fake chat). No backend/media service. |
| 20 | Multi-medication prescription builder | C | 🟡 | Add/remove medications + validation. |
| 21 | Allergy / current-medication reference | C | 🟡 | Allergy warning/context shown. |
| 22 | Prescription review + clinician confirmation | C | 🟡 | Confirm dialog before issuing. |
| 23 | Duplicate-submission prevention | C | 🟡 | UI submit lock/loading; backend idempotency still unknown. |
| 24 | Server-confirmed prescription status | C | ⛔ | Mock store returns demo ID/status/token; real server confirmation blocked. |
| 25 | Patient prescription list/detail | D | 🟡 | Implemented. |
| 26 | Secure token presentation | D | 🟡 | Demo token displayed; real token must come from backend. |
| 27 | QR rendering (server token only) | D | 🟡 | QR renders stored token (demo). No client token generation logic. |
| 28 | Expiry / verification information | D | 🟡 | Expiry/status shown. |
| 29 | Pharmacy dashboard | E | 🟡 | Implemented. |
| 30 | Token entry / verification result | E | 🟡 | Valid/invalid/expired/redeemed states (mock). |
| 31 | Invalid / expired / redeemed handling | E | 🟡 | Implemented (mock). |
| 32 | Dispensing confirmation | E | 🟡 | Confirmation + status update (mock). |
| 33 | Delivery order status | F | 🟡 | Implemented. |
| 34 | Preparation / dispatch status | F | 🟡 | Implemented (mock transitions). |
| 35 | Rider details (authorised only) | F | 🟡 | Demo rider details shown; real disclosure rules need backend. |
| 36 | ETA / live tracking | F | 🟡 | ETA shown (demo). No real live map/tracking service. |
| 37 | Delivery failure/cancel states | F | 🟡 | Failure state supported; cancel state modeled. |
| 38 | Loading / empty / error states | Shared | 🟡 | Present on key screens/forms/actions. |
| 39 | Responsive layouts (320–1440) | Shared | 🟡 | Responsive shell/layouts implemented; manual device sweep still recommended. |
| 40 | Accessibility (keyboard, semantics, contrast) | Shared | 🟡 (partial) | Basic semantic widgets/labels used; full audit not completed. |
| 41 | Unit / widget / integration tests | Shared | 🟡 (partial) | Widget + mock-store unit tests pass; no real-backend integration tests. |
| 42 | Security verification (roles, logging, storage) | Shared | ⛔/🟡 | Role guards in UI; no real secure token storage/backend auth/logging verification. |

## Demonstration-only / mock-backed areas (must be disclosed)

- All data (users, consultations, prescriptions, deliveries) is in-memory mock data.
- Auth is demo-only (no real backend/JWT/session refresh).
- Prescription tokens are demo tokens from mock store (not backend-issued).
- Pharmacy verification/dispensing and delivery updates mutate mock state only.
- Video/chat is unavailable placeholder (no simulated media).
