# My OD Frontend (Role 4)

Flutter frontend for **Role 4: Consultation & Pharmacy** (GP dashboard/consultation workspace/prescription builder, patient prescriptions/token/QR, pharmacy verification/dispensing, delivery tracking).

## Current mode
- **Default: Mock/demo mode** (`USE_MOCKS=true`).
- Backend source/OpenAPI is not present in this repository, so the app uses an in-memory mock store (`lib/mock/mock_store.dart`) for functional/demo flows.
- Real API client scaffolding is ready in `lib/core/network/` (`api_client.dart`, `api_endpoints.dart`).

## Run (local)
```bash
cd frontend
flutter pub get
flutter run -d web-server --web-port=8085 --web-hostname=127.0.0.1
# open http://127.0.0.1:8085
```

## Demo accounts
Password for all: `Password123!`
- GP: `gp@myod.demo`
- Patient: `patient@myod.demo`
- Pharmacy: `pharmacy@myod.demo`

## Connect to real backend (when available)
Run with:
```bash
flutter run -d web-server \
  --dart-define=USE_MOCKS=false \
  --dart-define=API_BASE_URL=http://localhost:8000
```
Then wire endpoint contracts in `lib/core/network/api_endpoints.dart` and replace mock store usage with real repository calls.

## Viewing the three intro screens on web
The three illustrated intro screens show the exact onboarding messages underneath each illustration. Completion is saved in browser `localStorage`, so returning users land on `/login`.
- Click **Replay intro** on the login screen, or
- Open `/onboarding?intro=1` directly (e.g. `http://127.0.0.1:8085/#/onboarding?intro=1`) to always view the three screens.

## Tests
```bash
flutter analyze
flutter test
```
