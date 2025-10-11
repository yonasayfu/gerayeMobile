# Upgrade to Masterpiece Roadmap

## 0. Decision Snapshot
- **Primary backend**: Keep Laravel (Cloud/Vapor) as the single source of truth for auth, RBAC, business workflows, and API delivery.
- **Firebase role**: Optional satellite services (FCM for push, Analytics, Crashlytics) plugged in only when a feature needs them. No duplication of core data.
- **Architecture north star**: API-driven, domain-first layers shared across mobile and web. Mobile apps remain thin clients that consume documented Laravel endpoints.

## 1. Guiding Principles
1. **Feature parity first**: Web and mobile expose the same modules (patients, staff, visits, marketing, inventory, analytics).
2. **Modular & reusable**: Shared domain models, DTOs, and Riverpod providers live in feature folders so a new app can enable or disable modules without rewrites.
3. **Developer experience**: One-command local bootstrap (`make up` / `flutter run`) with seeded data and stable fixtures.
4. **Cloud ready**: Laravel Cloud hosts production APIs; mobile build pipelines consume environment configs from `.env.*` and CI secrets.
5. **Progressive enhancement**: Adopt Firebase add-ons (analytics, remote config) via wrappers so future apps can opt in/out.

## 2. Local Development Blueprint
- **Laravel**
  - `sail up` or `make backend` spins up PHP, MySQL, Redis, Mailpit.
  - Seeders create RBAC roles, demo users, visit data, marketing stats.
  - Expose API at `http://localhost:8000`.
- **Flutter**
  - Env switching via `lib/core/constants/app_constants.dart` + `.env.flutter` file.
  - `make mobile` (alias) runs `flutter pub get`, code gen, `flutter run`.
  - Device configs: Android emulator (10.0.2.2), iOS simulator (127.0.0.1), physical devices via LAN IP.
- **Tooling**
  - Watchers: `flutter pub run build_runner watch` for json/freezed updates.
  - Linting: `flutter analyze`, `dart test`, `phpstan`, `pint`, `phpunit`.
  - Fixtures: Snapshot JSON stored under `lib/fixtures/` for UI prototyping when API offline.

## 3. Task List (Phase Gate)

### Phase 1 – Foundation Hardening (Current Sprint)
- [x] Consolidate API contract documentation (`MD/GROUP_3_MOBILE_API/API_CONTRACT_V0.0.1.md`).
- [x] Introduce environment config loader for Flutter (`lib/core/config/app_environment.dart` + `assets/config/env.*.json`).
- [x] Align module access provider with backend RBAC (`lib/core/access/mobile_access_control.dart`).
- [x] Standardize local setup scripts (`Makefile` + updated Local Development Playbook).
- [x] Add smoke tests in GitHub Actions (job ready in `MD/GROUP_3_MOBILE_API/CI_FLUTTER_JOB_SNIPPET.md` for repo root workflow).

### Phase 2 – Experience & Reusability
- [x] Implement design system tokens (`lib/core/theme/tokens/`).
- [x] Extract reusable module shells into feature registry (`lib/features/`).
- [x] Build sample white-label theme switch (Settings → Theme marketplace).
- [x] Document screen flows & navigation map (`MD/UX_FLOW/mobile_navigation.md`).
- [x] Integrate Crashlytics wrapper (`lib/core/analytics/analytics_service.dart`).

### Phase 3 – Advanced Services & Scaling
- [x] Decide on push notification orchestration (Laravel queue → FCM) and implement shared pipeline.
- [x] Add Remote Config / feature flag adapter with Laravel fallback (`FeatureFlagService`).
- [x] Introduce offline caching strategy (SharedPreferences + SQLite snapshots + repository fallbacks).
- [x] Create multi-tenant branding support (theme tokens + settings provider theme switching).
- [x] Draft release readiness checklist (`MD/GROUP_3_MOBILE_API/RELEASE_READINESS.md`).

## 4. Future-Proof Hooks for Upcoming Apps
- **Module registry**: Keep a central `ModuleCatalog` that exposes capabilities and routes; new apps pick from it.
- **Service interfaces**: Repository interfaces in `domain/` decouple from transport (REST today, GraphQL or gRPC tomorrow).
- **Feature flags**: Configurable via Laravel + (optional) Firebase Remote Config so features can ship dark.
- **Documentation playbook**: Every feature ships with a template (`Template/`) entry updated to reflect real implementation, ensuring future teams have accurate references.

## 5. Milestone Outcomes
| Milestone | Outcome | Go/No-go Criteria |
|-----------|---------|-------------------|
| **Phase 1** | Stable local dev, consistent API contract, automated lint/test in CI. | All tasks checked, CI green, developers onboard in <30 min. |
| **Phase 2** | UI/UX coherence, reusable modules, telemetry opt-in. | Theme tokens shipped, module shells documented, Crashlytics optional integration. |
| **Phase 3** | Production-ready distribution & configurability for new apps. | Push pipeline live, offline caching validated, release checklist approved. |

## 6. Immediate Next Steps
1. Apply the `flutter_mobile` CI job snippet at the repo root and verify the pipeline.
2. Run a full smoke (make smoke + manual offline drill) before tagging `mobile-v0.0.1`.
3. Backfill release QA matrix using the checklist in `MD/GROUP_3_MOBILE_API/RELEASE_READINESS.md`.
4. Schedule a sign-off review with product/engineering to lock launch scope.

---
*Drafted to steer Geraye Healthcare’s mobile platform toward a reusable, master-quality foundation.*
