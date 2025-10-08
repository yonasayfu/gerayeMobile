# Technical Plan — How (Geraye Healthcare)

Date: 2025-10-07

## Architecture
- Backend: Laravel 12, Sanctum, Spatie Permissions, Queues (Redis), Scheduler
- Frontend: Vue 3 (TypeScript) + Inertia.js, Vite, universal print templates
- Database: PostgreSQL with performance indexes and reporting views
- Mobile: Flutter (Riverpod, go_router, Dio/Retrofit), offline sync patterns

## Key Design Patterns
- DRY Validation: BaseResourceRequest + resource rules
- Export/Print: ExportableTrait + AdditionalExportConfigs + universal Blade templates
- RBAC: Role+Permission checks, module gating shared with frontend
- Reporting: DB views for service volume, revenue/AR, marketing ROI

## Data Model Notes
- Invoices: multi-visit via invoice_items, insurance company linkage
- Messaging: groups, reactions, attachments meta, pin/unpin, deleted-for columns
- Partnerships: partners, agreements, referrals, commissions, referral_documents, shared_invoices

## APIs & Integration
- REST (Laravel) with Sanctum, JSON responses compatible with Flutter clients
- Mobile: offline-first queue & conflict resolution (see `WEB_MOBILE_INTEGRATION_GUIDE.md`)

## Flutter Clean Architecture
- Layers and responsibilities:
  - Presentation: `Widgets` + `Riverpod` providers, UI-only logic
  - Application: `UseCases` (or Controllers) orchestrating domain operations
  - Domain: `Entities` and repository interfaces (pure Dart)
  - Data: `Repositories` implementations, `DataSources` (Retrofit/Dio, local DB), `DTOs` + mappers
- Navigation: `go_router` with typed routes; guards use auth state providers
- Networking: `Dio + Retrofit` clients, interceptors for tokens, error mapping
- State: `Riverpod` for DI/state; async loading patterns standardized
- Offline: local cache and queued mutations with conflict resolution strategies
- Testing: unit tests at domain/usecase level; widget tests for key screens
- References: `MD/mobile_project_handbook.md` (Clean Architecture section)

### Folder Structure (Example)
```
lib/
  core/
    network/dio_client.dart
    routing/app_router.dart
    utils/
  features/
    patients/
      presentation/
        pages/patient_list_page.dart
        widgets/patient_tile.dart
        providers/patient_list_provider.dart
      application/
        usecases/get_patients_usecase.dart
      domain/
        entities/patient.dart
        repositories/patient_repository.dart
      data/
        repositories/patient_repository_impl.dart
        datasources/patient_remote_ds.dart
        datasources/patient_local_ds.dart
        models/patient_dto.dart
```

### Dependency Rules
- Presentation → Application → Domain (depends only inward)
- Domain is pure Dart, no Flutter/Dio imports
- Data implements Domain repositories; wiring via Riverpod providers/DI
- No circular deps; navigation and platform code live in `core/`

### Example Flow (Patients)
- UI event: `PatientListPage` triggers `patientListProvider` refresh
- Application: `GetPatientsUseCase` invoked
- Domain: interface `PatientRepository.getPatients(query)`
- Data: `PatientRepositoryImpl` → `PatientRemoteDS.fetchPatients()` (Dio)
- Mapping: `PatientDTO` ↔ `Patient` via mappers
- State: provider exposes `AsyncValue<List<Patient>>` to widgets
- Offline: if network fails, fall back to `PatientLocalDS` cache

## Deployment & Ops
- Dockerized services; Render.com compatible
- ENV hardening, rate limiting, backups
- Monitoring and error tracking

## Testing Strategy
- Contract tests for Patients, Visit Services, Messaging
- Regression tests for Invoices (multi-visit totals; export/print)
- Permission policy tests for critical controllers

## 2-Week Action Plan
- UI consistency sweep (web)
- Invoices export/print config + tests
- API contract tests (patients, visits, messaging)
- RBAC matrix confirmation (module keys vs policies)
- Production readiness tasks (queues, cron, monitoring, backups)

---

## Concrete Code References
- Sidebar IA and gating: `resources/js/components/AppSidebar.vue` (groups, `hasModule()` mapping, `can()` permission checks)
- Routes: `routes/web.php` (dashboards, messaging inbox, reports hub)
- Export templates: `resources/views/print/universal-report.blade.php`, `resources/views/print/universal-single-record.blade.php`
- DRY validation docs: `DRY_VALIDATION_ARCHITECTURE.md`
- Roadmap & schema: `MD/GROUP_1_CORE_DOCS/PROJECT_ROADMAP.md`, `MD/GROUP_1_CORE_DOCS/DATABASE_SCHEMA.md`

## RBAC & Module Gating Mapping
- Backend module keys exposed via `ModuleAccess::forUser` align with sidebar gates:
  - tasking, patients, clinical, medical-documents, staff-ops, system, inventory, marketing, financial, reports, dashboards, events, insurance, partnerships, communication
- Ensure policies and permissions (`view X`, `manage marketing`, etc.) match sidebar visibility.

## Analytics & Reporting Views
- `service_volume_view`, `revenue_ar_view`, `marketing_roi_view` defined via migrations under `database/migrations/2025_08_24_*` and used by Reports controllers/routes.

## Ethiopia Context
- `ethiopian_calendar_days` table; region/woreda fields on events/recommendations/patients
- Bilingual fields in insurance/corporate entities

## Monitoring & SRE Practices
- p95 API latency < 200ms target; DB indexes (see `2024_01_22_*` and `2025_08_23_133156_*` migrations)
- Queues for heavy exports/notifications; scheduler for recurring analytics
- Error tracking and dashboards to be configured before go-live
