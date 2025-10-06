# Mobile App Gap Analysis & Action Plan

**Date:** 2025-10-05  
**Context:** Review of the Flutter mobile client against the Laravel backend (local PostgreSQL), consolidating findings from existing MD briefs and fresh code inspection.

## 1. Module Snapshot

| Module | Mobile Status | Backend Status | Immediate Impact |
| --- | --- | --- | --- |
| Authentication | Functional (login/logout) | Sanctum endpoints available | Works; ensure environment config and token refresh stability |
| Patients | Forms wired to repository but list/detail rely on mocks | API only exposes read endpoints | Creation/update/delete silently fail + data mismatch |
| Visits & Scheduling | UI present; providers expect full CRUD & detail endpoints | API limited to `my-schedule`, `store`, `update` (PATCH), no `/visit-services/{id}` | Visit list/detail screens break or show empty states |
| Messaging | Uses repository layer; sync expects wrapped responses | API mostly wrapped via `BaseApiController` | Should function, but response adapters still needed |
| Notifications | Providers call `/notifications` etc. | Routes exist (`permission:view notifications`) | Works after auth once wrapper alignment is done |
| Staff Directory | UI references repository; data classes match API minus pagination handling | API offers paginated `/staff` | Pagination/filters not implemented; risk of runtime errors |
| Inventory | Entire page uses `_getMockInventoryItems()` | API exposes inventory routes | Users never see live data |
| Marketing/Analytics | Pages read from mock/placeholder providers; Retrofit interfaces exist | API endpoints implemented (`MarketingController`, analytics routes) | No real consumption in app yet |
| Settings/Profile | Profile page works for basic fields | API `/me` and `/patients/me` available | Limited to read/update self; align additional fields |
| Sync/Offline | `SyncService` only handles users/messages; queue references missing endpoints | Backend `/sync/changes` is stub | Offline flow non-functional |
| Background Tasks | WorkManager wired, but tasks rely on failing sync | n/a | Background jobs churn with errors |

## 2. Key Findings Beyond Patients

1. **Mock-Driven Screens:** Inventory, marketing, dashboards, and sections of visits rely entirely on mock generators (`_getMockInventoryItems`, etc.), so production data never appears.
2. **Endpoint Drift:** Retrofit service assumes RESTful endpoints (`/visit-services`, `/staff/{id}` with PUT) that differ from Laravel's verbs and path naming. Example: mobile expects `GET /visit-services/{id}` while backend only offers `VisitServiceResource` via list or `my-schedule`.
3. **Response Wrappers:** Some controllers extend `BaseApiController` (providing `{ success, data, ... }`), others return raw `JsonResource`. `ApiResponse<T>` fails to parse when the wrapper is missing.
4. **Domain Layer Gaps:** `PatientRepository` references a non-existent domain entity; other repositories mix `Either<Failure, Model>` without full failure definitions, making error handling inconsistent.
5. **Sync Scope:** `SyncService` uploads/ downloads only `users`, `conversations`, `messages`. Patients, visits, staff, inventory data is never processed, so offline cache cannot hydrate clinical modules.
6. **Environment Management:** Base URL constants are duplicated (`AppConstants.apiBaseUrl` vs `ApiEndpoints.baseUrl`). `ApiEndpoints` never declares `patients` despite frequent usage.
7. **Testing Coverage:** No integration tests target API flows. `test/widget_test.dart` still contains Flutter template content.
8. **Deployment Readiness:** Android build targets are updated to Java 17, but iOS/CI workflows, secrets management, and release signing are not documented in the mobile repo.

## 3. Recommended Work Plan

### Phase A: Restore API Parity

- **Backend**
  - Expose patient `store`, `update`, `destroy` routes in `routes/api.php`, reusing validation rules from web controllers.
  - Add visit service detail endpoint or adjust policy to allow `/visit-services/{visitService}` for authorized roles.
  - Standardize API responses using a shared response helper (or extend existing `BaseApiController`) for patients, visits, and profile controllers.
  - Flesh out `/sync/changes` to include patients, visit services, staff, notifications with updated timestamps.

- **Mobile**
  - Define missing constants in `ApiEndpoints` (patients, visitServices, inventory, marketing).
  - Update Retrofit interfaces to reflect actual backend routes (e.g., `PATCH /visit-services/{visitService}`) and regenerate `.g.dart` files.
  - Implement response adapters so `ApiResponse<T>` gracefully unwraps both wrapped and raw `JsonResource` payloads.

### Phase B: Replace Mock Data & Complete Domain Layer

- Wire `patientsProvider` (list/detail) to `HealthcareRepository`, adding pagination support to UI components.
- Introduce `lib/domain/entities/patient.dart` and align repository return types (domain vs data models) or simplify by returning data models consistently.
- Inventory, marketing, analytics pages: replace `_getMock*` helpers with actual repository calls, create providers, and add error/loading states.
- Visits: reconcile tab filters (`today`, `scheduled`, `in_progress`, `completed`) with backend status values (Scheduled/In Progress/Completed/Cancelled) and adjust mapping.
- Notifications & staff: ensure pagination and permission errors are surfaced in UI instead of silent failures.

### Phase C: Offline & Background Sync

- Extend `SyncService` queue schema to include patients/visits/inventory tables; add DAO helpers for local storage (Hive/SQLite).
- Update `_downloadServerChanges` to process clinical modules and merge conflicts safely.
- Guard background tasks—exit early if sync prerequisites (auth token, API parity) fail, to avoid WorkManager loops.

### Phase D: QA & Deployment Prep

- Add regression tests: authentication flow, patient CRUD round-trip, visit scheduling, notification fetch.
- Configure CI (GitHub Actions or Codemagic) to run `flutter analyze`, `flutter test`, and backend PHPUnit suites.
- Document release process (Android keystore, iOS signing, environment variables). Reference `PRODUCTION_READINESS.md` and update with mobile-specific steps.
- Prepare staged rollout checklist: seed data parity, REST permissions, monitoring hooks.

### Execution Timeline Options

| Option | Scope | Duration | When to Choose |
| --- | --- | --- | --- |
| **A. Full Platform Delivery** | Execute Phases A–D (API parity, mock removal, sync, QA/deploy) | ~20 working days (4 weeks) | Recommended to deliver the complete web + mobile platform, including offline support |
| **B. Mobile MVP** | Phase A + high-value parts of Phase B (patients, staff, visits) | ~10 working days (2 weeks) | Use when you must ship mobile quickly with core workflows while deferring advanced modules |
| **C. Web Only** | Defer Phases A–D for mobile; maintain current web app | Immediate | Acceptable only if mobile can be postponed—mobile screens remain non-functional |

#### Suggested Week-by-Week Plan (Option A Baseline)
- **Week 1 – API Parity:** Patient & staff CRUD (Days 1–2), response wrapper standardization (Day 3), inventory/insurance/emergency endpoints (Days 4–5).
- **Week 2 – Replace Mocks:** Wire patients (Days 1–2), visits (Days 3–4), inventory + staff directories + dashboards (Day 5).
- **Week 3 – Sync & Stabilize:** Expand sync service (Days 1–3), harden background tasks & retry logic (Day 4), run targeted smoke tests (Day 5).
- **Week 4 – QA & Launch:** Automated tests and CI/CD (Days 1–2), regression and documentation updates (Days 3–4), production deployment + monitoring setup (Day 5).

#### Immediate Action Queue (Kickoff Checklist)
1. Expose RESTful CRUD endpoints for patients and staff in `routes/api.php`, applying consistent response wrapping.
2. Patch mobile `ApiEndpoints`/Retrofit interfaces and regenerate clients to target the new routes.
3. Execute manual end-to-end tests: mobile patient create/update/delete reflected in web admin and database.
4. Lock scope for Phase B modules (patients, visits, inventory, staff) and create implementation tickets referencing this document.
5. Align backend/mobile teams on response contract (success/data/message) before proceeding to other modules.

## 4. Outstanding Documentation vs Reality

- Existing plans (`MD/GROUP_3_MOBILE_API/*`) outline desired architecture but several tasks remain unfinished (e.g., “Complete patient data sync” in `MOBILE_APP_EXECUTION_PLAN.md`). Use this gap analysis to replace obsolete sections with concrete issue tracking.
- `MOBILE_SYNC_AUDIT.md` now cross-references patient-specific gaps and should be kept synchronized with backend progress.
- No central “issue tracker” MD existed; this new file serves that role. Consider mirroring it into your primary project management tool (GitHub Issues/Jira) for accountability.

## 5. Next Steps

1. Review and sign off Phase A tasks so backend/mobile expectations match.
2. Create implementation tickets per module (Patients, Visits, Inventory, Marketing, Sync) using the bullet lists above.
3. Schedule paired backend-mobile development sprints to avoid further drift.
4. After API parity is achieved, execute Phase B replacements module by module, verifying each against the web UI.
5. Once mocks are removed and sync flows stabilized, move into Phase C/D for offline robustness and deployment readiness.

---

*Maintained by: Codex Mobile Audit – update after each milestone to track remaining gaps.*
