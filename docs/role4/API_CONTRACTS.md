# Role 4 — API Contract Inventory

**Status: INCOMPLETE — blocked on backend source.**
Rules for this document:

- Every row is sourced from the repository (`README.md`, `Dockerfile`, `.env.example`).
- Anything not present in the repository is marked **UNKNOWN**, never guessed.
- Proposed shapes are labelled **PROPOSED (not agreed)** and must be confirmed
  by the backend owner before any client code depends on them.

---

## 1. Verified base configuration

| Item | Value | Source |
|---|---|---|
| ASGI entry point | `app.main:app` | `Dockerfile` |
| Local API origin | `http://localhost:8000` | README |
| OpenAPI UI | `GET /docs` | README |
| Health | `GET /health` | README |
| CORS origin | `http://localhost:3000` | `.env.example` |
| Access token lifetime | 30 minutes | `.env.example` |
| Refresh token lifetime | 7 days | `.env.example` |
| Auth mechanism | JWT (`PyJWT`) — transport **UNKNOWN** | `requirements.txt` |
| API prefix | **UNKNOWN** (only `/api/admin/users` is documented) | README |
| Error envelope | **UNKNOWN** | — |
| Pagination convention | **UNKNOWN** | — |
| Idempotency convention | **UNKNOWN** | — |
| Realtime transport | **UNKNOWN** (no WebSocket/SSE mention) | — |

## 2. Endpoints explicitly documented

| Method | Path | Auth / role | Request | Response | Status |
|---|---|---|---|---|---|
| GET | `/health` | public (assumed) | — | UNKNOWN | Documented only, no code |
| GET | `/docs` | public (assumed) | — | OpenAPI HTML | Documented only, no code |
| POST | `/api/admin/users` | admin | UNKNOWN (email, name, role) | UNKNOWN | Documented only, no code |

No other path appears anywhere in the repository.

## 3. Capabilities the backend claims to implement (endpoint mapping UNKNOWN)

These are domain capabilities named in the README. They are listed so contract
questions can be targeted; **no paths or payloads are asserted**.

| Capability | Evidence phrase in README | Role 4 dependency |
|---|---|---|
| Registration (patient only) | "Public registration = patient only" | Patient auth |
| Admin user provisioning | "GP/pharmacy/admin accounts are created by an admin" | GP/pharmacy login |
| Authentication / refresh | `ACCESS_TOKEN_EXPIRE_MINUTES`, `REFRESH_TOKEN_DAYS`, `PyJWT` | All |
| Symptom intake | README + role scope | GP consultation context |
| Red-flag triage | "Red-flag rules run first… emergencies are `escalated`" | GP queue priority |
| AI triage (consent-gated) | "AI (optional, consent-gated) can only raise urgency by one level" | Consultation context |
| Consultations | Project role scope; `CONSULTATION_FEE_MINOR`, `GP_SHARE_PERCENT` | Modules A–C |
| Prescription codes | "random, stored hashed, shown only to the patient, single-use, expiring, atomic claim" | Modules C–E |
| Pharmacy commission | `PHARMACY_COMMISSION_PERCENT` | Module E |
| Delivery | "a courier integration for delivery" (to be replaced) | Module F |
| Payments / wallet | Paystack webhooks, ledger, pesewas | Not Role 4 |
| Audit log | "Every sensitive read/write is written to `audit_logs`" | Security verification |

## 4. Contract questions that must be answered before UI implementation

### Authentication & session
1. Is the access token a `Bearer` header, an httpOnly cookie, or both?
2. What are the exact login/refresh/logout paths and payloads?
3. What claims are in the JWT (role, user id, pharmacy id, GP id)?
4. What is the refresh failure shape (401 vs 403) and rotation behaviour?
5. Is there a `GET /me` or equivalent profile endpoint?

### GP consultation domain
6. Consultation states and the allowed transitions (e.g. queued → active →
   completed) — exact enum values.
7. Triage priority representation (integer, enum, label, colour token) and
   whether it is server-computed only.
8. Case list filtering/search parameters and pagination shape.
9. Endpoints for patient summary, history, allergies, current medications,
   symptom intake and triage results.
10. Clinical note create/update semantics (draft vs saved), optimistic
    concurrency (`If-Match`/version), and audit behaviour.
11. Consultation completion endpoint and resulting status codes.
12. Escalation endpoint(s) and who may invoke them.

### Prescriptions
13. Prescription create request/response: per-medication fields actually
    accepted (name, strength, dose, route, frequency, duration, quantity,
    instructions), validation limits, and whether server identifiers are
    returned immediately.
14. Prescription status enum and who may transition it.
15. Whether an `Idempotency-Key` header is supported for create/submit.
16. Patient prescription list/detail paths and field-level disclosure rules.
17. Secure token contract: token format (opaque string?), expiry field,
    verification endpoint, single-use semantics, and whether a QR payload is
    server-provided or must be derived from the opaque token.
18. Pharmacy claim/verification/dispense endpoints and their failure states
    (invalid, expired, already redeemed, wrong pharmacy).

### Delivery
19. Delivery order model, status enum, ETA source, rider fields, and the
    authorisation rules for exposing rider data.
20. Whether live location exists at all; if not, polling/refresh semantics.

### Platform
21. Error body schema (code, message, field errors, correlation id).
22. Rate-limit headers and 429 behaviour.
23. Any WebSocket/SSE channel for queue or consultation updates.
24. OpenAPI JSON URL (`/openapi.json`?) and version.

## 5. PROPOSED client behaviour where the contract is silent (must be confirmed)

| Concern | Proposal | Risk |
|---|---|---|
| Base URL | `--dart-define=API_BASE_URL=…`, one config class | none |
| Auth transport | Bearer access token in memory; refresh token in secure storage only if the backend issues one to the client | wrong if cookies are used |
| Refresh | single-flight refresh on 401, then retry the original request once | needs backend rotation rules |
| Idempotency | send `Idempotency-Key` only if backend confirms support | duplicate submissions otherwise |
| Realtime | start with polling; switch only when a documented channel exists | stale queue |
| QR | render only the exact string returned by the backend token endpoint | must not invent tokens |

## 6. Required deliverable from the backend owner

1. Push the actual `app/` package, `alembic/`, `tests/` and `scripts/`.
2. Provide `GET /openapi.json` (or a committed `openapi.yaml`).
3. Provide seeded **synthetic** demo accounts for GP, pharmacy and patient.
4. Confirm the answers in §4 in writing (even a short contract note suffices).
5. Rotate the exposed `SECRET_KEY` and remove `.env` from git history.
