# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

Project: Flutter mobile app for Geraye Healthcare (Android, iOS, Web, Desktop targets present).

Common commands

Setup
- Install dependencies:
  - flutter pub get
- Generate code (required for Riverpod, Retrofit, JSON, Hive, Injectable):
  - One-off: dart run build_runner build --delete-conflicting-outputs
  - Watch: dart run build_runner watch --delete-conflicting-outputs

Run (development)
- Default device (auto-detect):
  - flutter run
- Specific device:
  - flutter run -d android
  - flutter run -d ios
  - flutter run -d macos | windows | linux | web
- Alternate entrypoints (use provided mains under lib/):
  - flutter run -t lib/main_simple.dart
  - flutter run -t lib/main_focused.dart
- Environment flags (wired via AppConstants.environment):
  - flutter run --dart-define=ENVIRONMENT=staging

Lint & format
- Static analysis:
  - flutter analyze
- Format code:
  - dart format .

Tests
- Run all tests:
  - flutter test
- Run a single test file:
  - flutter test test/widget_test.dart
- Filter by test name:
  - flutter test --name "<substring of test name>"
- Coverage:
  - flutter test --coverage
  - genhtml coverage/lcov.info -o coverage/html   # requires lcov installed

Builds (CI/release)
- Android APK (debug/release):
  - flutter build apk --debug
  - flutter build apk --release
- Android App Bundle (Play Store):
  - flutter build appbundle --release
- iOS:
  - flutter build ios --debug
  - flutter build ios --release
- Pass environment at build time when needed:
  - flutter build apk --release --dart-define=ENVIRONMENT=production

Configuration hotspots
- API base and versioning: lib/core/constants/app_constants.dart
  - baseUrl, apiVersion, apiBaseUrl, timeouts, environment flags
- REST endpoints and URL builders: lib/core/constants/api_endpoints.dart
- Dependency Injection setup (GetIt + Injectable): lib/core/di/injection.dart (generated wiring in lib/core/di/injection.config.dart)
- Networking client & interceptors (Dio + auth header): lib/core/network/dio_client.dart
- Background sync: lib/core/sync/background_sync_service.dart
- Notifications (FCM + local notifications): lib/core/notifications/notification_service.dart
- Routing (go_router + guards): lib/core/router/app_router.dart

High-level architecture

Overall pattern: Clean Architecture with Riverpod state management and DI via GetIt/Injectable.
- Presentation (UI/state)
  - Location: lib/presentation
  - State management: flutter_riverpod with codegen (riverpod_annotation); providers live under lib/presentation/providers (e.g., auth_provider.dart → generates auth_provider.g.dart)
  - Navigation: go_router configured via routerProvider with redirect guards for auth, persona, and module access
  - Pages are grouped by feature domains (auth, patients, visits, staff, messages, notifications, analytics, etc.) and wired via AppRoutes

- Domain (business logic)
  - Location: lib/domain
  - Entities encapsulate core models (e.g., user, message, module_access)
  - Use cases in lib/domain/usecases/* orchestrate business operations
  - Repository interfaces in lib/domain/repositories define contracts used by use cases

- Data (integration layer)
  - Location: lib/data
  - Remote API: Retrofit service interface in lib/data/datasources/healthcare_api_service.dart (codegen to *_api_service.g.dart) backed by Dio; endpoints centralized in ApiEndpoints
  - Models: JSON-serializable DTOs in lib/data/models with *.g.dart generated
  - Repository implementations in lib/data/repositories bridge Domain repositories to data sources
  - Local data sources use Hive and SharedPreferences; secure items via FlutterSecureStorage
  - Network client (lib/core/network/dio_client.dart) injects Bearer token from SecureStorage and normalizes errors into typed exceptions

- Core (cross-cutting)
  - Constants and configuration: lib/core/constants/* (AppConstants, ApiEndpoints)
  - DI module and generated injector: lib/core/di/*
  - Routing setup: lib/core/router/app_router.dart (route table, guards, helpers)
  - Utilities/services for analytics, storage, formatting, validation, background sync, and notifications

Application bootstrap
- Entry: lib/main.dart
  - Initializes Firebase (best-effort), Hive, DI, BackgroundSyncService, NotificationService
  - Wraps MaterialApp.router in ProviderScope; router provided by routerProvider
- Alternate entrypoints: lib/main_simple.dart, lib/main_focused.dart, etc. Use -t to target when running

Auth, access control, and routing
- Auth state via Auth Riverpod provider (lib/presentation/providers/auth_provider.dart)
- GoRouter redirect enforces:
  - Splash → Login/Home based on auth/loading
  - Module-based access checks using user.modules (ModuleAccess)
  - Persona gating via mobilePersonaProvider with unsupported role route fallback

Code generation notes
- Whenever you change:
  - Riverpod @Riverpod classes, Retrofit @RestApi interfaces, @JsonSerializable models, Hive type adapters, or @injectable registrations
- Regenerate with:
  - dart run build_runner build --delete-conflicting-outputs
  - or keep a watcher running during development

Important README highlights applied here
- Use flutter pub get, flutter run, platform-specific run flags, flutter analyze, dart format, flutter test, and build commands as listed above
- For coverage, generate HTML with lcov’s genhtml if available

Platform notes
- Native projects exist for Android (android/), iOS (ios/), macOS (macos/), Windows (windows/), Linux (linux/), and Web (web/)
- Push notifications require platform setup (APNs on iOS, FCM on Android); NotificationService tolerates missing Firebase config during development
