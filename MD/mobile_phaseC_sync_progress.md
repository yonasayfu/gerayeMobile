## Phase C – Offline Sync Progress

### 2025-10-06

- **Visit action offline queueing** – extended the sync pipeline so completion and cancellation use the same queueing path as check-in/out. The sync worker now fans out `/visit-services/{id}/complete` and `/visit-services/{id}` (DELETE) requests when back online, reusing `_buildVisitActionPayload` for geo/timestamp metadata (`lib/core/sync/sync_service.dart:237`).
- **UI fallbacks for offline completion/cancel** – if the live call fails with `NetworkFailure`, the action is queued and the user gets a non-blocking toast while lists/detail providers refresh the affected visit tabs (`lib/presentation/pages/visits/visits_page.dart:434`).
- **Completion metrics decision** – keep the lightweight confirmation dialog. All clinical metrics (billing, follow-ups, medications) already live on the checkout screen, so requiring a second prompt here would duplicate work. Instead we will enforce the workflow by greying out “Complete” until checkout metadata exists (tracked for Phase C follow-up).
- **Analyzer cleanup plan** – defer mass warning fixes until Phase C stabilises. When ready: (1) prune unused imports (`lib/core/database/database_service.dart`, `lib/core/storage/*`, sync files); (2) replace `print` with `log` helpers under `AppLogger`; (3) migrate color usage away from deprecated `.withOpacity`/`surfaceVariant`; (4) audit legacy files like `services/api_service.dart` that still reference removed dependencies. Target: dedicated cleanup branch once offline flows ship.
- **Core resource sync hooks** – `_syncCreateOperation`, `_syncUpdateOperation`, and `_syncDeleteOperation` now route queued `patients`, `visit_services`, `staff`, and inventory operations (requests/stock adjustments) to their REST counterparts so Phase C can start queueing full CRUD flows (`lib/core/sync/sync_service.dart:231`).
- **Repository queuing** – patient/staff/inventory repositories now enqueue mutations when offline. Patients return local placeholder models so the UI reflects pending records, while staff/inventory flows bubble a standard `AppConstants.offlineQueueMessage` that the providers translate into local state updates (`lib/data/repositories/healthcare_repository.dart:239`, `lib/data/repositories/patient_repository_impl.dart:21`, `lib/presentation/providers/staff_provider.dart:183`, `lib/presentation/providers/inventory_provider.dart:168`).
- **Offline list fallbacks** – patient & staff lists read from the cached payload when the network is down, and refresh the cache after successful fetches so Phase C smoke tests can run fully offline (`lib/presentation/providers/patient_provider.dart:122`, `lib/presentation/providers/staff_provider.dart:169`).
- **Inventory offline surface** – inventory items/requests now hydrate from `LocalStorageService` when API calls fail, while successful fetches refresh the cache (`lib/presentation/providers/inventory_provider.dart:74`).
- **SQLite cache tables** – added dedicated cache tables for patients, staff, visits, inventory items/requests so SyncService persists server snapshots alongside shared-preferences caches (`lib/core/database/database_service.dart:120`, `lib/core/sync/sync_service.dart:485`).
- **Conflict-aware hydration** – SyncService now resolves server vs. local data using `ConflictResolutionService`, keeping pending offline edits when queue entries exist while still refreshing caches (`lib/core/sync/sync_service.dart:615`, `lib/core/sync/background_sync_service.dart:230`).
- **Background sync guardrails** – Workmanager tasks now skip when auth is missing, respect connectivity checks, and apply exponential backoff via SharedPreferences before rescheduling retries (`lib/core/sync/background_sync_service.dart:107`).
- **Inventory caching groundwork** – SyncService now persists inventory items/requests into LocalStorage so future providers can hydrate from the same offline store (`lib/core/sync/sync_service.dart:482`, `lib/core/storage/local_storage_service.dart:216`).
- **Visit completion gating** – the “Complete” action is hidden until checkout metrics exist, preventing premature completion when the follow-up/billing payload is still missing (`lib/data/models/visit_service_model.dart:200`, `lib/presentation/pages/visits/visits_page.dart:126`).
- **Marketing cache coverage** – marketing campaigns/leads now persist into both SharedPreferences and SQLite so Riverpod controllers can hydrate immediately when offline (`lib/core/sync/sync_service.dart:500`, `lib/presentation/providers/marketing_provider.dart:66`).
- **Next steps** – surface offline queueing inside repository/UI flows (patients CRUD, staff availability, inventory adjustments) and expand background sync guardrails (auth refresh, exponential backoff, prioritized retries) before wider rollout.

### 2025-10-07

- **Messaging offline cache & queue** – conversations/messages now hydrate from SQLite caches (`conversations_cache`, `messages_cache`) with conflict-aware merges so chat history is available without the API (`lib/core/database/database_service.dart:218`, `lib/core/sync/sync_service.dart:594`).
- **Repository fallback logic** – `MessageRepositoryImpl` reads local caches when `ConnectivityService` reports offline, queues sends through `OfflineQueueManager`, and persists pending messages with client-side `local_id` markers (`lib/data/repositories/message_repository_impl.dart:64`).
- **Sync pipeline coverage** – background sync uploads queued chat operations and reconciles server payloads, removing local placeholders on success (`lib/core/sync/sync_service.dart:253`).
- **Local storage service** – added dedicated message upsert helpers so shared-preferences mirrors SQLite caches for quick hydration (`lib/data/datasources/message_local_datasource.dart:178`).
- **Validation plan** – documented offline queue test flow (enqueue while `ConnectivityService` reports offline, reconnect, trigger `syncAll()`, confirm placeholders cleared) so QA can close the remaining Phase C checklist item once run on device:
  1. Launch the mobile app, sign in, and open any existing conversation.
  2. Disconnect network (flight mode) so `ConnectivityService.isConnected` returns false.
  3. Send a new chat message; confirm it appears with the “Sending…” pill and exists in `messages_cache` (`sqlite3 app_database.db "SELECT id, data FROM messages_cache ORDER BY updated_at DESC LIMIT 1;"`).
  4. Restore connectivity, ensure WorkManager background sync or manual `SyncService.syncAll(force: true)` runs, and wait for success.
  5. Re-open the thread; the queued message should now show server status (no “Sending…” pill). Verify the placeholder row is cleared from SQLite and the server now lists the message.
- **Messaging UI** – conversations and chat screens now bind to the new Riverpod providers so the app surfaces cached history, loading states, and queued sends instead of mock placeholders (`lib/presentation/pages/messages/conversations_page.dart`, `lib/presentation/pages/messages/chat_page.dart`).

### 2025-10-08

- **Automated offline queue validation** – added dedicated unit tests covering message send queueing and queue wake-up on connectivity return (`test/data/repositories/message_repository_impl_test.dart`).
- **Test results** – `flutter test test/data/repositories/message_repository_impl_test.dart` passes, confirming local caching, payload metadata (`local_id`), and sync kick-offs behave as expected when offline.
- **Analyzer snapshot** – `flutter analyze` still reports the legacy warnings tracked earlier (duplicate theme args, `withOpacity`, `print` usage, etc.); no new issues introduced, cleanup remains scheduled for the post-Phase C pass.
- **Status** – offline queue checklist item closed; Phase C now fully ✅ pending broader analyzer cleanup/QA tasks slated for Phase D.

### 2025-10-09

- **Visit card schedule context** – `VisitCard` now derives precise start/end timestamps from actual, check-in, and scheduled fields, formats day/time ranges with `intl`, and exposes consistent duration messaging so staff can see the real window at a glance (`lib/presentation/widgets/healthcare/visit_card.dart`).
- **Location detail enhancements** – the visit card location row hydrates a cached future that resolves coordinates, computes device-to-patient distance with Geolocator, and exposes a guarded map deeplink while handling permission/service failures gracefully (same file). Runtime caching prevents repeated async work when the list rebuilds.

### 2025-10-11

- **Repository-level offline fallback** – `HealthcareRepositoryImpl` now caches full pagination payloads for patients, visits, and inventory items via `LocalStorageService`, returning the cached snapshot whenever connectivity drops so Riverpod providers get consistent data without custom fallback logic (`lib/data/repositories/healthcare_repository.dart:207`, `lib/data/repositories/healthcare_repository.dart:345`, `lib/data/repositories/healthcare_repository.dart:892`).
- **Cache validation note** – QA can simulate airplane mode, load each module, and confirm the repository surfaces cached data rather than erroring. Reset between runs by calling `getIt<LocalStorageService>().clearAllCaches()` from the debug console (or reinstalling the app) so cache TTL can be validated cleanly.
- **Feature flag bootstrap** – `FeatureFlagService` layers environment defaults with `/api/v1/feature-flags` so release toggles (offline mode, push orchestration, analytics) can flip without shipping a new build (`lib/core/config/feature_flag_service.dart`).

