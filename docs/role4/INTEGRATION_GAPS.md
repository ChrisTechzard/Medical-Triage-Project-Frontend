# Role 4 — Integration Gaps and Blockers

**As of 2026-12-13 (Phase 0).** Each gap names its owner, impact and the exact
unblock action. Nothing here may be papered over with mock data presented as
working integration.

---

## B1 — Backend source code is absent (CRITICAL)

- **Evidence:** the repository contains 10 root files; `app/`, `alembic/`,
  `tests/`, `scripts/` do not exist locally or on `origin/main`/`origin/Bdhdj`.
- **Impact:** cannot start the API, cannot read routes/schemas, cannot generate
  typed clients, cannot integrate, cannot test end-to-end.
- **Owner:** backend team (Abusu704).
- **Unblock:** push the real backend package and migrations.

## B2 — No OpenAPI document (CRITICAL)

- **Evidence:** no `openapi.json`/`yaml` committed; `/docs` unreachable because
  nothing runs.
- **Impact:** Role 4 must not invent request/response fields. Typed DTOs and
  repository contracts cannot be finalised.
- **Unblock:** commit the OpenAPI export or provide a running environment URL.

## B3 — No frontend baseline or agreed framework (HIGH)

- **Evidence:** no `pubspec.yaml`, no `package.json`, no design tokens, no
  assets in the repository.
- **Impact:** framework choice must be agreed before creating structure, to
  avoid a second competing frontend architecture.
- **Recommendation:** Flutter (README explicitly references an "OpenAPI
  contract for the Flutter team"; Flutter 3.44.8 is installed). See
  `IMPLEMENTATION_PLAN.md` §2. Awaiting product-owner confirmation.
- **Unblock:** confirm Flutter vs React/Next.js.

## B4 — Design reference images not supplied (HIGH)

- **Evidence:** the mandate references supplied design images; no image/design
  files exist in the repository or project folders. A 105-second local screen
  recording (`~/2026-12-13 00-53-17.mp4`) exists but cannot be verified as the
  reference by this session.
- **Impact:** visual fidelity to the My OD identity cannot be verified beyond
  the written tokens in the mandate.
- **Unblock:** place reference images in the repository (e.g.
  `docs/role4/reference/`) or confirm the video is the reference.

## B5 — Pharmacy/token/delivery contracts owned by Role 9 (HIGH)

- **Evidence:** README only says courier integration must be replaced; no
  token verification or delivery contract is published.
- **Impact:** Modules E and F cannot be implemented beyond documented stubs.
- **Unblock:** Role 9 publishes token verification, pharmacy assignment and
  delivery status contracts.

## B6 — Realtime transport undefined (MEDIUM)

- **Impact:** consultation queue and delivery tracking freshness strategy is
  undecided.
- **Unblock:** confirm WebSocket/SSE/polling and intervals.

## B7 — Local database not provisioned (MEDIUM)

- **Evidence:** MySQL 8.0.46 listens on `127.0.0.1:3306`; `.env` credentials are
  rejected with `ERROR 1045`. No Docker containers running.
- **Impact:** even with source restored, the API cannot migrate or serve.
- **Unblock:** backend team provides a working local setup recipe with
  synthetic seed data, or approve `docker compose up` with that stack.

## B8 — Committed secrets (HIGH, security)

- **Evidence:** `.env` is tracked with a non-placeholder `SECRET_KEY` and DB
  password despite `.gitignore`.
- **Impact:** signing key exposure; any real environment using it is
  compromised.
- **Unblock:** rotate secrets, `git rm --cached .env`, purge history, keep
  `.env.example` only.

## B9 — Video/chat service availability unknown (MEDIUM)

- **Evidence:** no WebRTC/media/chat dependency or endpoint in the repo.
- **Impact:** Module B must mark video/chat unavailable unless the backend
  confirms otherwise.
- **Unblock:** backend confirms whether any media service exists.

## B10 — CI, test baseline and demo accounts absent (MEDIUM)

- **Evidence:** no workflows, no tests, no seed scripts, no demo credentials.
- **Impact:** regression detection and role-based verification cannot start.
- **Unblock:** backend provides tests, seed script and synthetic accounts.

---

## Dependency matrix

| Role 4 need | Depends on | Status |
|---|---|---|
| Auth + role navigation | Role 5 backend/auth | Blocked (B1, B2) |
| GP queue + triage display | Role 6 queue, Role 7 triage | Blocked (B1, B2) |
| Consultation workspace | Role 5/6 APIs | Blocked (B1, B2) |
| Clinical notes | Role 5 API + audit | Blocked (B1, B2) |
| Prescription builder | Backend prescription API | Blocked (B1, B2) |
| Patient prescription + QR | Role 9 token contract | Blocked (B1, B2, B5) |
| Pharmacy verification/fulfilment | Role 9 pharmacy service | Blocked (B5) |
| Delivery tracking | Role 9 delivery service | Blocked (B5) |
