# Role 4 — Status Report (Current)

## Responsibilities (Role 4 scope)
- GP dashboard, consultation queue, case detail, consultation workspace.
- Clinical notes/diagnosis/follow-up/completion/escalation UI.
- Prescription builder and prescription UI flows.
- Patient prescription list/detail/token/QR view.
- Pharmacy dashboard, token verification, dispensing confirmation.
- Delivery tracking/status UI.
- Frontend integration readiness (API layer), testing, docs, demo.

## Completed (this workspace)
- Flutter frontend implemented in `frontend/` (Role 4 demo, mock-backed).
- Responsive role-based shells for GP/Patient/Pharmacy.
- All major Role 4 screens/flows implemented with mock data and interactions.
- Real-backend API client scaffold added (`lib/core/network/*`).
- `flutter analyze` clean; `flutter test` passing (6 tests).
- Local preview server started: `http://127.0.0.1:8085`.

## Mock-backed (temporary, clearly labelled)
- Auth, consultations, prescriptions/tokens, pharmacy verify/dispense, delivery updates.
- No fake video/chat; placeholder marked unavailable.

## Blocked on other roles/team
- Backend source/OpenAPI/endpoints + seeded demo users (Role 5/6/7/8/9 backend owners).
- Real token/QR issuance/verification/dispensing contract (Role 9).
- Real delivery/courier contract (Role 9).
- Original UI/UX design images for pixel-fidelity verification.

## How to run/demo
See `frontend/README.md`. Demo password: `Password123!` (gp@myod.demo / patient@myod.demo / pharmacy@myod.demo).
