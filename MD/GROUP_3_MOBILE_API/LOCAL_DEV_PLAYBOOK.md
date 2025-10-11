# Local Development Playbook — Mobile + Laravel

## 1. Prerequisites
- PHP 8.2+, Composer
- Node.js 18+, npm
- Flutter SDK (3.22+) with Android/iOS toolchains
- MySQL/Postgres (matching Laravel `.env`)

## 2. One-time Setup
### Backend (Laravel)
```bash
make setup                             # install composer deps, copy .env
php artisan migrate --seed             # creates RBAC roles + demo users
```

### Mobile (Flutter)
```bash
cd gerayehealthcare-mobile-app
make mobile-bootstrap                  # flutter pub get + build_runner
```

Update `assets/config/env.development.json` if your API is not running on `10.0.2.2`.

## 3. Daily Workflow
### Start backend API
```bash
make backend                           # http://127.0.0.1:8000
# optional: make backend-queue        # queue/notifications
```

### Launch Flutter app
```bash
cd gerayehealthcare-mobile-app
make run-android                       # or make run-ios / make run-web
```

### Static analysis & tests
```bash
make analyze                           # flutter analyze
make test                              # flutter test
make smoke                             # analyze + test + coverage
```

## 4. Environment & Feature Flags
- Launch with `flutter run --dart-define=APP_ENV=<env>` (development/staging/production).
- Environment JSON lives under `assets/config/env.<env>.json` with keys:
  ```json
  {
    "baseUrl": "https://api.example.com",
    "apiVersion": "v1",
    "enableAnalytics": true,
    "featureFlags": {
      "offlineMode": true,
      "pushNotifications": true
    }
  }
  ```
- `FeatureFlagService` merges the JSON defaults with `/api/v1/feature-flags` so backend overrides apply automatically.

## 5. Test Accounts
See `MD/GROUP_3_MOBILE_API/API_CONTRACT_V0.0.1.md` and Laravel seeders for the latest demo users/roles (super admin, executive, clinician, inventory).

## 6. CI Hooks
`.github/workflows/ci.yml` includes the `flutter_mobile` job so CI runs:
1. `flutter pub get`
2. `flutter pub run build_runner build --delete-conflicting-outputs`
3. `flutter analyze`
4. `flutter test --reporter=expanded`
5. `flutter build apk --debug`

Keep local `make smoke` green so CI mirrors developer machines.

---
*Last updated: 2025-10-11*
