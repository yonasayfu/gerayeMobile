# Phase D – Mobile CI/CD Pipeline

**Date:** 2025-10-08  
**Owner:** Mobile team

## Workflow Summary

- Added `.github/workflows/mobile-ci.yml` to execute Flutter quality gates on every push to `main`/`develop` and on pull requests.
- Pipeline steps:
  1. Checkout code.
  2. Provision Java 17 (Android tooling) and Flutter `3.24.2`.
  3. Cache pub packages by `pubspec.lock` hash.
  4. Run `flutter pub get`.
  5. Execute `flutter analyze` (configured with `continue-on-error: true` until legacy warnings—duplicate theme args, `withOpacity`, prints—are resolved).
  6. Run full unit suite via `flutter test`.
  7. Build a debug APK and upload it as a workflow artifact for quick smoke installs.
- Added placeholder job documenting that Laravel backend CI/CD runs from the server repository; see `MD/PRODUCTION_READINESS.md` for backend commands.

## Usage Notes

- Analyze step currently surfaces warnings/errors but does not fail the build; once analyzer cleanup task lands, remove `continue-on-error` to enforce strict linting.
- Debug APK artifact appears under the workflow run as `app-debug-apk`.
- For release builds, extend the workflow with signing secrets and `flutter build appbundle`.

## Next Actions

1. Mirror Laravel Cloud deployment commands in backend repository workflow (coordinate with server team).
2. Add analyzer cleanup task to backlog so CI can enforce lint gate.
3. Consider adding integration test matrix (`flutter test --platform chrome`, integration tests) after Phase D QA stabilizes.
