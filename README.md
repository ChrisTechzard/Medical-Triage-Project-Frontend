# Remote Diagnosis and Triage System — AI Triage Prototype

A FastAPI prototype that accepts patient-reported symptoms, checks a limited set
of demonstration warning phrases, optionally creates a neutral Gemini summary,
and returns a conservative preliminary pathway.

> **Clinical safety:** This repository is not a clinically validated triage protocol
> or a medical device. Do not use it to make real patient-care decisions. A negative
> red-flag result does not rule out an emergency. Clinical content and rules require
> review, validation, and approval by qualified healthcare professionals before use.

## Run locally (Windows PowerShell)

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
Copy-Item .env.example .env
uvicorn main:app --reload
```

On macOS/Linux, activate with `source .venv/bin/activate`.
API: `http://127.0.0.1:8000`; interactive docs: `http://127.0.0.1:8000/docs`.

Set `GEMINI_API_KEY` in your local `.env` to enable optional summarization.
Gemini is not used to detect emergencies or decide the care pathway.

## Database foundation

The initial SQLAlchemy foundation is in `app/database/`:

- `app/core/config.py` — loads application settings from environment variables and `.env`.
- `app/database/base.py` — shared declarative base for future ORM models.
- `app/database/connection.py` — creates the SQLAlchemy engine and session factory, and exposes `get_db` for FastAPI dependencies.
- `alembic/env.py` — loads the shared model metadata and database URL for migrations.

The default database URL in code is local SQLite so the application can be imported
without requiring MySQL. The supplied `.env.example` uses MySQL. To use MySQL locally,
make sure MySQL is running and keep the URL's host, username, password and database
name consistent with your local server.

The database session dependency is ready, but the current API endpoints do not yet
read or write database records. No ORM entities or migration revisions have been
created yet. We will add models before generating the first migration; do not expect
`alembic upgrade head` to create tables at this stage.

## Docker

```bash
Copy-Item .env.example .env   # PowerShell; create and configure .env first
docker compose up --build
```

Docker Compose starts MySQL, Redis and the API. The API receives its MySQL URL from
the Compose service configuration. The current application does not yet use Redis,
and database migrations are not automatically run at container startup.

## Tests

```bash
pytest -q
```

## Current module layout

- `main.py` — FastAPI request validation and orchestration.
- `app/core/` — application settings.
- `app/database/` — SQLAlchemy base, engine and session dependency.
- `alembic/` — migration environment (no model revisions yet).
- `symptom_checker/` — patient-input normalization.
- `red_flag_detection/` — limited phrase-based demonstration checks.
- `triage/` — conservative pathway selection from explicit inputs.
- `ai_service/` — optional Gemini summarization only.
- `safety/` — response gates based on explicit trusted flags.
- `first_aid/` — lookup for clinician-approved entries (currently empty).
- `tests/` — unit tests.

## Known limitations and next development work

1. The red-flag phrase list is deliberately small and is not clinically complete.
   It needs clinician-authored rules, multilingual/local phrasing, validation data,
   and documented false-negative/false-positive testing.
2. There is no clinically approved urgency classifier yet. Until one is implemented,
   non-emergency cases return `assessment_required`; the system must not guess
   between urgent and routine GP care.
3. The first-aid knowledge base is empty. Do not add guidance without a qualified
   clinical reviewer, authoritative source, review date, and versioning.
4. The safety function checks explicit flags and response presence; it is not
   a reliable natural-language diagnosis or medication classifier.
5. Database models, authentication, consent, access controls, audit logging,
   encryption, retention/deletion controls, monitoring and privacy review are still
   required before handling real patient data.
6. Configure production CORS origins and HTTPS. Never commit `.env` or secrets.


## Database models (initial foundation)

The database layer now includes SQLAlchemy models for:

- `User`: account identity, email, password hash, role and activation state.
- `Patient`: patient profile linked one-to-one to a user.
- `Doctor`: clinician profile, unique licence number and an explicit verification flag (new doctor profiles are unverified by default).
- `Consultation`: a patient request, optionally assigned to a doctor, with a controlled workflow status.

The initial Alembic revision is `20261222_0001`. Alembic imports `app.models` to register model metadata.

### Apply the initial migration

After configuring `.env` and installing dependencies, run:

```powershell
alembic upgrade head
```

To run the test suite:

```powershell
pytest -q
```

These are persistence foundations, not a production-ready clinical system. Consultation reasons may contain sensitive health information: use access controls, encryption, audit logging, retention rules and applicable privacy/legal review before handling real patient data. Doctor verification must be completed by an authorized human process; the flag is not automatic proof of licensure. No model or endpoint makes a diagnosis or independently determines clinical urgency.
