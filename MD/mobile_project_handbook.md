# Geraye Healthcare Mobile – Deep Technical Handbook

This document is the canonical reference for understanding, maintaining, and extending the Geraye Healthcare mobile application. It is deliberately exhaustive: read it end-to-end to learn Flutter through the lens of this codebase, or jump to specific sections when you need a reminder.

---

## 1. Purpose & Audience

- **For teammates new to Flutter** – learn the framework by studying a production-grade app.
- **For future-you** – use this handbook as the boilerplate manual before starting new healthcare or enterprise projects.
- **For reviewers** – trace any feature from the UI down to the API call or offline queue.

Each section links to concrete file paths so you can open the exact implementation in your editor.

---

## 2. Flutter Primer with Project References

### 2.1 Core Flutter Concepts (Beginner)

- **Widget Tree** – Every screen is composed of widgets. Start at `lib/main.dart` → `ProviderScope` → `GerayeApp`. Pages such as `lib/presentation/pages/patients/patients_page.dart` build nested widgets (Scaffold → ListView → custom cards).
- **Stateless vs Stateful** – Most screens use Riverpod instead of Stateful widgets. When you do see a `StatefulWidget` (e.g., `visit_check_in_page.dart` for form state), look at `_VisitCheckInPageState` for local state variables.
- **Layouts** – `Column`, `Row`, `Expanded`, `Flexible`, `SizedBox`, `Padding`, and `Card` are everywhere. Inspect `lib/presentation/widgets/healthcare/visit_card.dart` for a real-world layout.
- **Hot Reload / Restart** – Run `flutter run`, press `r` in the terminal for hot reload (UI only) or `R` for hot restart (full widget tree rebuild). Configuration is documented in Section 21.

### 2.2 Intermediate Concepts (Project-Specific)

- **State Management (Riverpod)** – Providers act as controllers. `StateNotifierProvider` manages mutable state, e.g., `patient_provider.dart`. Read Section 10 for the anatomy of a provider.
- **Navigation (go_router)** – Declarative routing lives in `lib/core/router/app_router.dart`. Guards rely on auth and persona providers.
- **Async & Futures** – Providers often return `AsyncValue`. UI layers call `ref.watch(provider)` and handle `.when(data/error/loading)`.
- **Modular File Organization** – Presentation-layer folders mirror business modules (patients, visits, staff, inventory, etc.) to keep code discoverable.
- **Theming** – Centralized in `lib/core/theme/app_theme.dart` + constants from `lib/core/constants/app_constants.dart`.

### 2.3 Advanced Patterns Used Here

- **Dependency Injection (injectable + get_it)** – Singletons configured in `lib/core/di` remove manual wiring.
- **Networking (Dio + Retrofit)** – Strongly typed REST clients defined in `lib/data/datasources/healthcare_api_service.dart`.
- **Code Generation** – `json_serializable` for DTOs, `injectable_generator` for DI. Run `flutter pub run build_runner build --delete-conflicting-outputs` after schema changes.
- **Offline Queueing** – `SyncService` manages a SQLite-backed queue, Workmanager jobs, and cached payloads for offline resilience.
- **Background Services** – `BackgroundSyncService` integrates with Workmanager to run sync in the background, even when the app is closed (Android) or scheduled (iOS).
- **Secure Storage** – Authentication tokens and user info live in Keychain/Keystore via `SecureStorageService`.

### 2.4 Daily Workflow Tips

1. `flutter pub get`
2. `flutter pub run build_runner build --delete-conflicting-outputs`
3. `flutter run` (attach to desired device)
4. Use hot reload for UI tweaks, hot restart after DI/route changes.
5. Run `flutter analyze` before staging changes.

---

## 3. High-Level Architecture

```
lib/
├── core/          # Cross-cutting systems (DI, network, sync, storage, router, theme)
├── data/          # Retrofit datasources, json_serializable models, repository impls
├── domain/        # Pure Dart entities + repository contracts
├── presentation/  # UI pages + Riverpod providers + widgets
├── services/      # Legacy helpers slated for deprecation
└── main*.dart     # Entry points
```

- **Core** isolates infrastructure so feature code remains clean.
- **Data** translates API payloads to domain entities and handles offline fallback.
- **Domain** keeps business logic independent of frameworks.
- **Presentation** is the Flutter UI layer using Riverpod for state.
- **Services** remains for compatibility (avoid adding new logic here; migrate to data/core layers instead).

---

## 4. Entry Points

- `lib/main.dart` – production build with full feature set.
- `lib/main_focused.dart`, `main_minimal.dart`, `main_simple.dart` – trimmed builds for profiling or demos.
- `lib/main_old.dart` – legacy shell retained for reference.

All entry points perform the same bootstrap: configure DI, hydrate caches, initialize background sync/notifications, then run the router-based app.

---

## 5. Dependency Injection & Service Location

### 5.1 Configuration

- `lib/core/di/injection.dart` defines `@module` factories (SharedPreferences, Dio, etc.) and triggers `configureDependencies()`.
- Generated file `lib/core/di/injection.config.dart` registers singletons (SyncService, BackgroundSyncService, OfflineQueueManager, HealthcareRepository, etc.). Do not edit by hand—regenerate with build_runner.

### 5.2 Usage

- In providers or services, call `final repo = getIt<HealthcareRepository>();`.
- For widgets that need DI, either use Riverpod providers or directly call `getIt` if the widget is not within a provider context.
- Make sure to add new bindings via annotations before running build_runner.

---

## 6. Project Structure (Tree + Responsibilities)

```
lib/core/
├── access/                 # Persona & role-based capability checks
├── analytics/              # Hooks for analytics providers
├── constants/              # AppConstants, environment/base URL, color seeds
├── database/               # sqflite DatabaseService & migrations
├── di/                     # injectable registration
├── error/, errors/         # Failure & Exception hierarchies
├── network/                # DioClient, NetworkInfo, connectivity wrappers
├── notifications/          # NotificationService
├── router/                 # AppRouter (go_router)
├── storage/                # LocalStorageService (SharedPreferences)
├── sync/                   # SyncService, BackgroundSyncService, OfflineQueueManager
├── theme/                  # AppTheme, typography helpers
└── utils/                  # Formatters, validators, etc.

lib/data/
├── datasources/            # Retrofit interfaces (remote) + local data sources
├── models/                 # json_serializable DTOs per module
└── repositories/           # Concrete repository implementations (e.g., HealthcareRepositoryImpl)

lib/domain/
├── entities/               # Plain Dart entities (Patient, Staff, VisitService, etc.)
├── repositories/           # Abstract repositories (contracts)
└── usecases/               # Placeholder folder ready for command/query segregation

lib/presentation/
├── pages/                  # UI screens organized by module
├── providers/              # Riverpod state notifiers & async providers
├── theme/                  # Supplemental theme utilities
└── widgets/                # Shared Flutter widgets (cards, dialogs, components)

lib/services/               # Legacy API helper classes (phase-out plan)
```

Use this tree to locate the exact layer you need when making changes.

---

## 7. Application Boot Flow

1. **Bindings & Preferences** – `WidgetsFlutterBinding.ensureInitialized()`, SharedPreferences, Hive (if enabled).
2. **configureDependencies()** – registers all DI singletons.
3. **Background Setup** – calls to `BackgroundSyncService.initialize()` and `NotificationService.createChannels()`.
4. **runApp** – wraps everything in `ProviderScope` and spins up `MaterialApp.router` using the GoRouter provider.
5. **Router Redirects** – `routerProvider` consults `authProvider` + `mobilePersonaProvider` to keep unauthorized users out of protected routes.

---

## 8. Networking & API Access

### 8.1 Dio Client (`lib/core/network/dio_client.dart`)

- Adds `Authorization: Bearer <token>` header for authenticated calls.
- Wraps responses/errors into domain exceptions (`AppException`).
- Handles GET/POST/PUT/DELETE/UPLOAD in strongly typed manner.

### 8.2 Retrofit Services (`lib/data/datasources/healthcare_api_service.dart`)

- Example: `@GET('/patients')` returns `ApiResponse<PaginationModel<PatientModel>>`.
- Visit actions: `@POST('/visit-services/{id}/check-in')`, etc.
- Inventory: `@POST('/inventory/items/{id}/adjust-stock')`, `@GET('/inventory/requests')`.
- Marketing, analytics, messaging, insurance endpoints also defined here.

### 8.3 Networking Helpers

- `NetworkInfo` (`lib/core/network/network_info.dart`) provides `isConnected` & `onConnectivityChanged` using `connectivity_plus`.
- `AppConstants.apiBaseUrl` sets default API host; override with `--dart-define API_BASE_URL=...` for builds.

---

## 9. Authentication Lifecycle

- **Repository**: `lib/data/repositories/auth_repository_impl.dart` handles login/register/logout/refresh using Retrofit datasources.
- **Storage**: `SecureStorageService` keeps tokens and user JSON secure. Tokens are injected into requests by `DioClient`.
- **Auth Provider**: `lib/presentation/providers/auth_provider.dart` exposes `AuthState` (loading, authenticated, user data). Router uses it to redirect.
- **Persona Mapping**: After login, modules available to the user determine persona (`lib/presentation/providers/persona_provider.dart`).
- **Logout**: Clears secure storage, stops background sync tasks, and pushes user back to login.

---

## 10. State Management (Riverpod Controllers)

- **Controllers** – Each `StateNotifier` acts like a “controller” in MVC terms. Example: `PatientListNotifier` fetches data, manages paging, caches results, and exposes the current state to the UI.
- **AsyncValue** – Many providers return `AsyncValue<T>`; UI calls `.when(data, loading, error)` reflecting states without boilerplate.
- **Provider Types**:
  - `StateNotifierProvider` – mutable state (lists/forms).
  - `FutureProvider` – one-shot async operations (inventory requests).
  - `Provider` – derived state or simple services (persona provider).
- **Access Patterns**:
  - `ref.watch(provider)` to rebuild UI when data changes.
  - `ref.read(provider.notifier)` to invoke mutations (create, update, refresh).

Controllers live alongside their module (e.g., `lib/presentation/providers/patient_provider.dart`), so you always know where to wire new UI.

---

## 11. Offline & Sync Mechanics

- **LocalStorageService** – caches JSON snapshots for patients, staff, visits, inventory items/requests, notifications, etc. (`lib/core/storage/local_storage_service.dart`).
- **DatabaseService** – manages sqflite DB with tables for users, messages, conversations, and `sync_queue` (`lib/core/database/database_service.dart`).
- **SyncService** – orchestrates upload/download (`lib/core/sync/sync_service.dart`). Steps:
  1. Upload queued operations (patients, visit services, staff, inventory adjustments/requests).
  2. Download server changes (`/sync/changes` endpoint; pending backend alignment).
  3. Cache clinical datasets for offline access.
  4. Clean old queue entries (retry limit, TTL).
- **OfflineQueueManager** – listens to connectivity, enqueues sync tasks when device reconnects.
- **BackgroundSyncService** – schedules Workmanager tasks for periodic sync.
- **ConflictResolutionService** – placeholder for conflict strategies (server wins, client wins, merge) to implement later.

When you add new modules, extend `LocalStorageService` and `SyncService` to store & replay new datasets.

---

## 12. Navigation & Access Control

- **Routes** enumerated in `AppRoutes` (`lib/core/router/app_router.dart`).
- **GoRouter** uses `redirect` to enforce:
  - Auth state (login vs home vs splash).
  - Persona-based module access (patients, staff, marketing, etc.).
  - Unsupported roles redirected to `UnsupportedRolePage`.
- **Deep Links / Dynamic Routes** – Paths include parameters like `/patients/:id`; use `state.params['id']` inside routing builder to fetch data.
- **Navigation Helpers** – `AppNavigation` helper (not shown above) provides convenience methods (e.g., `AppNavigation.toVisitCheckIn`).

To add new screens: define route constant, add GoRoute entry with builder, implement page widget, wire providers/data.

---

## 13. Theming & UI System

- **AppTheme** (`lib/core/theme/app_theme.dart`): defines light/dark color schemes, component theming, gradients, text styles.
- **Customization**:
  - Update `AppConstants.primaryColorValue` and friends to rebrand colors.
  - Adjust padding/radius constants in `AppConstants` (`defaultPadding`, `defaultBorderRadius`).
  - Override `ThemeData` properties if you need custom typography.
- **Shared Widgets**: `lib/presentation/widgets/healthcare/` contains cards, forms, status chips. Reuse them to keep UI consistent.
- **Responsive Patterns**: Many pages use `LayoutBuilder` or `MediaQuery` to adapt (check marketing dashboards).

When editing UI, locate the page in `presentation/pages/<module>` and its widgets in `presentation/widgets`. Create new widgets in the same folder to keep modules cohesive.

---

## 14. Module Deep Dives (Where & How to Modify)

### 14.1 Patients

- **UI Files**: `presentation/pages/patients/`
  - `patients_page.dart` – list with filters.
  - `patient_detail_page.dart` – overview, visits, notes.
  - `patient_form_page.dart` – create/update form.
- **Controllers**: `presentation/providers/patient_provider.dart` (list) & `patient_form_provider.dart` (form submission), `visit_provider.dart` (patient visit details).
- **Models**: `data/models/patient_model.dart` (full schema). Domain entity lives at `domain/entities/patient.dart`.
- **Repository**: `data/repositories/healthcare_repository.dart:247` and domain-level `data/repositories/patient_repository_impl.dart` for reuse across modules.
- **Datasources**: `data/datasources/healthcare_api_service.dart` (`getPatients`, `createPatient`, etc.).
- **Offline Behavior**: List hydrates from cache (`patient_provider.dart:_hydrateFromCache`), CRUD operations queue when offline.
- **How to edit UI/logic**:
  1. Update DTO model if backend fields change (run build_runner afterwards).
  2. Adjust repository to map new fields.
  3. Update provider to handle new filters or state.
  4. Modify UI widgets/pages to display fields.
  5. Update sync/queue normalization if new fields required (`_normalizePatientPayload`).

### 14.2 Visits

- **UI**: `presentation/pages/visits/` – list, detail, check-in/out, forms.
- **Controllers**: `presentation/providers/visit_provider.dart` (lists, detail), plus check-in/out pages manage local form state.
- **Model**: `data/models/visit_service_model.dart` includes computed getters (`isInProgress`, `hasCheckoutSummary`).
- **Repository**: `healthcare_repository.dart` methods `getVisitServices`, `checkInVisit`, `checkOutVisit`, `completeVisit`, `cancelVisit`.
- **Offline**: Visit actions queue under `visit_actions` table in sync service. Pending actions indicated in `visit_card.dart` by reading `sync_queue`.
- **Editing**: Extend `VisitServiceModel` for new fields, update UI pages, adjust `_buildVisitActionPayload` to transmit new info, ensure queue normalization includes extra fields.

### 14.3 Staff

- **UI**: `presentation/pages/staff/` – list, detail, schedule, availability dialog.
- **Controllers**: `staff_provider.dart` (list, availability updates), `visit_provider.dart` for staff schedule.
- **Model**: `data/models/staff_model.dart` (availability, experience, user profile).
- **Repository**: `healthcare_repository.dart:520` (list, detail, update availability) & offline queue for updates.
- **Offline**: Staff list caches; availability updates queue with `_applyLocalAvailabilityUpdate`.
- **Editing**: Update `staff_page.dart` for UI changes, `staff_provider.dart` for new filters, repository/datasource for new API functionality.

### 14.4 Inventory

- **UI**: `presentation/pages/inventory/inventory_page.dart` (tabs for items/requests, stock adjustments, request dialogs).
- **Controllers**: `inventory_provider.dart` (list, adjustments, requests).
- **Models**: `data/models/inventory_item_model.dart`, `data/models/inventory_request_model.dart`.
- **Repository**: `healthcare_repository.dart:860` -> get items, adjust stock, create requests.
- **Offline**: Items/requests cached; adjustments queue `inventory_adjustments`, requests queue `inventory_requests`.
- **Editing**: Update DTOs, repository parsing, provider caching, and UI cards (`inventory_item_card` if present). Run build_runner after schema tweaks.

### 14.5 Marketing & Leads

- **UI**: `presentation/pages/marketing/` – campaigns, leads, dashboards.
- **Controllers**: `marketing_provider.dart` (auto-generated by previous contributor).
- **Models**: `data/models/marketing_campaign_model.dart`, `marketing_lead_model.dart`, `marketing_analytics_model.dart`.
- **Repository**: `healthcare_repository.dart` marketing section (getMarketingCampaigns, getMarketingLeads, createLead, convertLead, getMarketingAnalytics).
- **Offline**: Currently uses live data; plan to extend caching once critical modules stabilized.
- **Editing**: Add new analytics panels by updating provider queries and building dashboards with charts in `marketing_page.dart`.

### 14.6 Analytics

- **UI**: `presentation/pages/analytics/analytics_page.dart` – aggregated charts.
- **Controllers**: Combined providers fetching `getDashboardAnalytics`, `getPatientAnalytics`, etc.
- **Repository**: Analytics methods in `healthcare_repository.dart` (see Section 13).
- **Editing**: Update provider queries, add new datasets to charts, ensure caching is provided if offline analytics needed.

### 14.7 Messaging & Notifications

- **Messaging UI**: `presentation/pages/messages/` (conversations, chat). Pulls from `MessageRepositoryImpl` (not fully shown above) and uses local database tables for offline storage.
- **Notifications**: `presentation/pages/notifications/notifications_page.dart` + `NotificationService` for subscriptions.
- **Offline**: Conversations & messages stored in SQLite tables defined in `DatabaseService._createTables()`.
- **Editing**: Adjust message DTOs, repository, local datasource, UI components. For push updates rely on NotificationService hooking into Firebase or local channels.

### 14.8 Settings & Profile

- **UI**: `presentation/pages/settings/settings_page.dart`, `presentation/pages/profile/profile_page.dart`.
- **Providers**: `settings_provider.dart` (if present) or direct repository calls.
- **Repository**: `SettingsRepositoryImpl` uses SharedPreferences + secure storage.
- **Editing**: Add toggles by updating repository, provider, and UI. Remember to store values in `LocalStorageService` or `SecureStorageService` depending on sensitivity.

### 14.9 Scanning & Utilities

- **Scanner**: `presentation/pages/scanner/scanner_page.dart` uses device camera / barcode packages. Ensure permissions set in AndroidManifest & Info.plist.

---

## 15. Service Layer & Legacy Utilities

- `lib/services/api_service.dart` – original HTTP helper (uses `http` package). New code should leverage Retrofit + Dio; this file remains for older screens that haven’t been migrated.
- `lib/services/data_service.dart` – minimal wrappers around shared preferences; gradually replace with `LocalStorageService` methods.

---

## 16. Local Development vs Production Deployment

### 16.1 Local (Laravel on localhost)

1. Start Laravel API: `php artisan serve --host=0.0.0.0 --port=8000`.
2. Ensure database (PostgreSQL) seeded with sample data.
3. Run Flutter app targeting `http://10.0.2.2:8000` (Android emulator). For iOS simulator use `http://127.0.0.1:8000`; update `AppConstants.baseUrl` or pass `--dart-define` accordingly.
4. Use sample credentials or register new user. Sync service will queue operations if API unreachable.

### 16.2 Production (Laravel Cloud)

1. Deploy Laravel API with proper HTTPS and CORS settings.
2. Configure environment variables for base URL, Firebase, push tokens, etc.
3. Build release: `flutter build apk --dart-define API_BASE_URL=https://api.prod-domain.com`.
4. Update notification configuration and Workmanager constraints per production policies.
5. Run final QA (Section 21) before Play Store submission.

---

## 17. Tooling & Build Runner Workflow

- **Code Generation**: `flutter pub run build_runner build --delete-conflicting-outputs` regenerates `.g.dart` files for models, `injection.config.dart`, and Retrofit clients.
- **Analyzer**: `flutter analyze` (currently flags legacy issues: unused imports, `print`, deprecated `withOpacity`, etc.). Plan a cleanup branch once feature work slows.
- **Formatting**: `dart format lib test` or rely on IDE auto-format.
- **Testing (planned)**: add widget tests for patient CRUD, visit check-in/out; integration tests for offline queue/resync flows.

---

## 18. Extending the Boilerplate

When adding a new module (e.g., “Pharmacy”):

1. **Model** – Create DTO in `lib/data/models/` with `@JsonSerializable`. Generate via build_runner.
2. **API** – Add Retrofit endpoints in `healthcare_api_service.dart`.
3. **Repository** – Extend `HealthcareRepository` interface + implementation with new methods. Handle offline queue and caching.
4. **Domain Entity** – Add to `lib/domain/entities/` if you want separation.
5. **Provider** – Create Riverpod notifier under `presentation/providers/`.
6. **UI** – Build pages/widgets under `presentation/pages/pharmacy/` and `presentation/widgets/pharmacy/`.
7. **Routing** – Register route in `AppRouter` with persona/module permissions.
8. **Sync** – Update `SyncService` + `LocalStorageService` for caching/offline queueing.
9. **Docs** – Append this handbook with the new module description.

---

## 19. Outstanding Cleanup & Future Enhancements

1. **Analyzer Debt** – Remove unused imports (`dart:io`, `package:hive/hive.dart`, `package:injectable/injectable.dart` from storage classes) and replace `print` statements with structured logging.
2. **Deprecated APIs** – Replace `.withOpacity` with `.withValues()` or Material 3 color harmonization (`ColorScheme.surfaceContainerHighest`).
3. **Router Logging** – Swap `print` in `AppRouter` redirect for a logger respecting release builds.
4. **Sync Endpoint Alignment** – Finalize `/sync/changes` backend contract so `SyncService` download step populates the expected keys (patients, staff, inventory, clinical data).
5. **Conflict Resolution** – Implement merge/last-write-wins logic in `ConflictResolutionService` for patient/staff/inventory updates.
6. **Background Sync Guards** – Add auth refresh, exponential backoff, connectivity gating to Workmanager jobs.
7. **Analytics & Marketing** – Add offline caches and queueing for marketing modules once Phase C core modules stabilize.
8. **Automated Tests** – Build unit tests for providers and end-to-end tests for critical flows.

---

## 20. Quick Reference Paths

- `lib/core/constants/app_constants.dart`
- `lib/core/theme/app_theme.dart`
- `lib/core/router/app_router.dart`
- `lib/core/network/dio_client.dart`
- `lib/core/sync/sync_service.dart`
- `lib/core/storage/local_storage_service.dart`
- `lib/presentation/providers/patient_provider.dart`
- `lib/presentation/providers/staff_provider.dart`
- `lib/presentation/providers/inventory_provider.dart`
- `lib/presentation/pages/visits/`
- `lib/data/repositories/healthcare_repository.dart`
- `lib/data/models/`

Keep this list handy when navigating the project.

---

## 21. Development Checklist & Best Practices

1. **Before coding** – Run `flutter pub get`. If models/DI changed, run build_runner.
2. **While coding** – Keep terminal open with `flutter run`; use hot reload for UI tweaks.
3. **After coding** – `flutter analyze` and (optionally) `dart format`.
4. **Testing** – Run targeted tests once they are added (future work).
5. **Documentation** – Update this handbook and relevant module docs in `MD/` after major changes.

### 21.1 Common Commands

```
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
flutter analyze
dart format lib test
```

### 21.2 Troubleshooting

- If build_runner fails because of Retrofit annotations, ensure all endpoints have explicit return types and no optional generics.
- If Workmanager throws capability warnings on iOS, verify background fetch is enabled in Xcode project.
- If the app cannot reach Laravel locally, confirm the correct base URL (10.0.2.2 for Android emulator, 127.0.0.1 for iOS simulator) and that backend is listening on all interfaces.

---

## 22. Additional Learning Resources

- [Flutter Official Docs](https://docs.flutter.dev)
- [Riverpod Documentation](https://riverpod.dev)
- [go_router Cookbook](https://pub.dev/packages/go_router)
- [Dio + Retrofit Tutorial](https://pub.dev/packages/retrofit)
- [Workmanager Package Docs](https://pub.dev/packages/workmanager)
- [Firebase Messaging (for notifications)](https://firebase.google.com/docs/cloud-messaging)

Review these alongside the code to deepen your understanding of the patterns in this app.

---

## 23. Next Steps Checklist (Phase C → D)

- [ ] Align `/sync/changes` backend payload with new cached datasets.
- [ ] Harden background sync guardrails & retry logic.
- [ ] Complete analyzer cleanup branch and enforce lint rules.
- [ ] Add automated tests for patient/staff/inventory offline flows.
- [ ] Prepare release documentation (`PRODUCTION_READINESS.md`) before Phase D QA & deployment.

Keep this handbook updated as you complete each item.

