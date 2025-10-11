# Mobile Release Readiness & Observability Checklist

_Last updated: 2025-10-11_

## 1. Build & CI Pipeline
- [ ] **CI command matrix** – confirm `flutter pub get`, `flutter analyze`, `flutter test`, and `flutter build appbundle --profile` run in the pipeline (GitHub Actions or GitLab CI). Add caching for `~/.pub-cache` and Gradle to keep runs under 10 minutes.
- [ ] **Environment injection** – CI must pass `--dart-define APP_ENV=staging` for staging builds and `APP_ENV=production` for release. Store environment JSON files under `assets/config/` (already committed) and validate checksum during the workflow.
- [ ] **Secrets management** – configure encrypted variables for API base URLs, Firebase options, and keystore passwords. Never commit `key.properties` or `.p12` files.
- [ ] **Artifact signing** – archive release `.aab` (Android) and `.ipa` (iOS) to the CI artifacts bucket for QA. Retain at least the latest 5 builds for rollback.

## 2. Telemetry & Crash Reporting
- [ ] **Analytics flag** – verify `assets/config/env.production.json` has `"enableAnalytics": true` (staging can mirror production for validation). Development should remain `false` for noise-free debugging.
- [ ] **Analytics provider** – wire `AnalyticsService` to Firebase Analytics or the agreed SDK before flipping the production flag. Update `README` with the chosen provider and link to the console.
- [ ] **Crash reporting** – integrate Crashlytics/Sentry and wrap `runApp` with the chosen handler. Confirm fatal/non-fatal reports appear in dashboards using staging build.
- [ ] **Push telemetry** – ensure FCM tokens register correctly by checking `/api/v1/push-tokens` and Laravel `notification_logs` (if enabled). Document alert types per persona in QA matrix.

## 3. Release QA Matrix
- [ ] **Persona coverage** – for Super Admin, CEO, Clinician, and Inventory roles, validate login, push notifications, offline caching, and CRUD flows. Track outcomes in `QA/phase3_matrix.xlsx` (create if missing).
- [ ] **Offline drills** – execute the cached data test plan (patients, visits, inventory) with airplane mode toggles. Capture screenshots/video for release sign-off.
- [ ] **Store compliance** – confirm privacy policy, data-safety form, and content ratings artifacts exist prior to Play/App Store submission.
- [ ] **Regression smoke** – run scripted smoke (login → dashboard cards → patient detail → visit check-in/out → inventory adjust) on both Android and iOS physical devices.

## 4. Observability Runbook
- [ ] **Logging** – replace residual `print` statements with centralized logger before release (tracked in `flutterAnalyze.md`).
- [ ] **Uptime checks** – add Pingdom/UptimeRobot monitors for the Laravel API and queue workers.
- [ ] **Incident response** – define on-call escalation path; document in `MD/OPERATIONS/incident_runbook.md` (create if missing). Include steps for revoking a build (Play Console staged rollout halt, App Store version removal).
- [ ] **Metrics dashboard** – wire Laravel Horizon/queue metrics and Firebase Analytics dashboards into shared Notion/Looker page for leadership visibility.

## 5. Hand-off Verification
- [ ] **Release checklist sign-off** – run through `MD/DEPLOYMENT_STATUS.md` items and record completion date + owner.
- [ ] **Tagging** – tag git repo with `mobile-v1.0.0` once release is approved. Store changelog in `MD/RELEASE_NOTES/mobile_v1.0.0.md`.
- [ ] **Knowledge transfer** – produce short Loom or screenshot guide for admins covering notification settings, analytics toggles, and cache-clearing steps.
- [ ] **Post-release monitoring** – schedule 48-hour post-launch review meeting to inspect crash rates, ANRs, and API error logs.

> ✅ When every box on this checklist is complete, Phase 3 “Release Readiness & Observability” is considered done.
