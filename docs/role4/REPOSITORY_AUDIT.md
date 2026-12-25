# Role 4 — Repository Audit (Phase 0)

**Project:** My OD — collaborative remote healthcare platform
**Role:** 4 — Mobile / Web Frontend Developer (Consultation & Pharmacy)
**Audit date:** 2026-12-13
**Auditor:** Role 4 implementation session

> Evidence-based audit. Every claim below was produced by inspecting the local
> clone and the public remote. Nothing is inferred from the recommended
> architecture. Where the repository is silent, it is marked **UNKNOWN**.

---

## 1. Repository identity

| Item | Value |
|---|---|
| Local path | `/home/chris_techzard/Documents/Software Project/remote-diagnosis-and-triage-system` |
| Branch | `main` tracking `origin/main` (up to date) |
| Remote | `https://github.com/Abusu704/remote-diagnosis-and-triage-system.git` (public) |
| HEAD | `8afa114` — *Merge pull request #1 from Abusu704/Bdhdj* |
| Authors | `Abusu704 <204221586+Abusu704@users.noreply.github.com>` |
| Commits | `cd45467` (2026-12-02), `48b1f0c` (2026-12-09), merge `8afa114` (2026-12-12) |
| Working tree | **Clean** — 0 modified, 0 untracked |
| Local branches | `main`; remote `origin/Bdhdj`, `origin/main` (identical content) |
| Clone time | 2026-12-13 00:54 (per directory mtime and shell history) |

## 2. What actually exists

The entire tracked repository is **10 files** (confirmed in the local clone and
in the public GitHub API tree):

```
.dockerignore
.env
.env.example
.gitignore
Dockerfile
README.md
__init__.py        (empty)
alembic.ini
docker-compose.yml
requirements.txt
```

Directories that the README and tooling require but which **do not exist**:

- `app/` — no `app/main.py`, routers, models, schemas, services, core
- `alembic/` — no migration environment or versions
- `tests/` — no test suite
- `scripts/` — no `create_admin`
- any frontend project (Flutter, React, Next.js) — none

`git ls-tree` of `origin/Bdhdj` also returns only these 10 files. The backend
source was never pushed; the two "Add files via upload" commits added only the
root configuration/documentation skeleton.

## 3. Declared stack (documentation claims, not verified code)

From `README.md`, `requirements.txt`, `Dockerfile`, `alembic.ini`, `.env.example`:

| Layer | Declared |
|---|---|
| Framework | FastAPI ≥0.115, Uvicorn ≥0.30 |
| ORM / DB | SQLAlchemy ≥2.0, MySQL (PyMySQL ≥1.1), Alembic ≥1.13 |
| Validation | Pydantic ≥2.7, pydantic-settings ≥2.3 |
| Auth | PyJWT ≥2.8, bcrypt ≥4.1 |
| Infra | Redis ≥5.0, python-multipart, httpx |
| Tests | pytest ≥8.0 |
| Payments | Paystack (HMAC-SHA512 webhooks, integer pesewas) |
| AI | Gemini (consent-gated, optional) |
| CORS default | `http://localhost:3000` |
| Token lifetimes | access 30 min, refresh 7 days (`.env.example`) |

Documented business rules (README only): patient-only public registration;
GP/pharmacy/admin accounts provisioned by an admin; red-flag rules run first;
emergency cases are `escalated`, never queued; AI may raise urgency by one
level only; prescription codes are random, stored hashed, shown only to the
patient, single-use, expiring and atomically claimed; prices server-side;
ledger-derived balances; sensitive reads/writes audited.

**These are claims. No implementation file exists to confirm any of them.**

## 4. Documented endpoint surface

Only three concrete endpoints are named anywhere in the repository:

| Method | Path | Source |
|---|---|---|
| GET | `/health` | README |
| GET | `/docs` | README (interactive OpenAPI) |
| POST | `/api/admin/users` | README |

`Dockerfile` CMD runs `alembic upgrade head && uvicorn app.main:app`, which
confirms the expected ASGI entry point is `app.main:app` but that module is
absent. No OpenAPI JSON/YAML is committed. No route table, no status-code
contract, no role matrix.

## 5. Current runtime status

| Check | Result |
|---|---|
| `.venv` | absent |
| Python backend deps (`fastapi`, `sqlalchemy`, `pydantic`, `pytest`, `pymysql`) | **not installed** |
| `alembic upgrade head` | cannot run — no `alembic/` directory |
| `uvicorn app.main:app` | cannot run — no `app/` package |
| `pytest -q` | cannot run — no tests |
| MySQL server | listening on `127.0.0.1:3306` (MySQL 8.0.46) |
| DB credentials from `.env` (`healthcare_user`) | **access denied** — DB not provisioned |
| Docker Engine | 29.10.2, daemon running, 0 containers |
| Docker Compose stack | not started |
| Backend health endpoint | not reachable (nothing running) |
| OpenAPI document | not available |

## 6. Toolchain available on this machine

| Tool | Version |
|---|---|
| Python | 3.12.3 |
| Node.js | 24.24.0 |
| npm | 12.2.3 |
| Flutter | 3.44.8 stable (Dart 3.12.2, DevTools 2.57.0) |
| Docker | 29.10.2 (daemon running) |
| MySQL | 8.0.46 client + server |
| PostgreSQL client | not installed |
| Git | 2.43.0 |

## 7. Existing frontend and reusable components

**None in this repository.** There is no Flutter project, no `pubspec.yaml`, no
web app, no component library, no design tokens, no assets.

Adjacent, **unrelated** local project noticed during inspection:

- `/home/chris_techzard/MEDILINK` — a separate research prototype
  (React 18 + Vite + TypeScript + Tailwind frontend; FastAPI + SQLAlchemy
  backend with 63 route decorators). It uses a different brand and a different
  domain model (appointments, consent, no pharmacy/triage/prescriptions).
  It has **15 uncommitted changes belonging to its author** and was **not
  modified** during this audit. It can inform component patterns only; it is
  not the My OD codebase.

## 8. Security observations (no secret values recorded)

1. **`.env` is committed and tracked** even though `.gitignore` lists `.env`.
   Ignoring a file does not untrack it. The committed file contains a
   non-placeholder 86-character `SECRET_KEY` and a non-example
   `DATABASE_URL` with a password. In a public repository this is a credential
   exposure. **Action (backend owner): rotate the signing key and any DB
   password that was ever real, then `git rm --cached .env`.**
2. `.env.example` correctly contains placeholders and empty Paystack/Gemini
   keys.
3. No patient data, fixtures, or binaries are present.
4. `CORS_ORIGINS=http://localhost:3000` is the only hint about the expected
   frontend origin. It is not evidence of a chosen framework.

## 9. Verdict

- The repository is a **configuration/documentation skeleton**, not a working
  backend. It cannot be started, migrated, tested or introspected.
- A Role 4 API inventory **cannot be produced from source**. Any endpoint list
  beyond the three documented routes would be invention, which this mandate
  forbids.
- Frontend work that calls "the real backend" is **blocked** until the backend
  source and OpenAPI contract are available.
- The design reference images referenced by the mandate are **not in the
  repository** and not present as files in the project directories.

## 10. Evidence commands used

```bash
git -C <repo> status --short --branch
git -C <repo> remote -v
git -C <repo> ls-files
git -C <repo> ls-tree -r --name-only origin/Bdhdj
git -C <repo> log --all --oneline
curl https://api.github.com/repos/Abusu704/remote-diagnosis-and-triage-system/git/trees/main?recursive=1
test -d app / alembic / tests / frontend / .venv
python3 -c "import fastapi"            # ModuleNotFoundError
mysql -h localhost -u healthcare_user  # ERROR 1045
docker info; docker ps
flutter --version; node -v; python3 --version
```
