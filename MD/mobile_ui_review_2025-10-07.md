# Mobile UI Functional & Layout Audit – 2025-10-07

## Scope
- Patients, Visits, Inventory, Staff, Marketing/Analytics, Messaging, Settings/Auth entry points
- Verified primary buttons/FABs, filters, and navigation callbacks
- Noted remaining placeholder flows and layout/style items flagged by analyzer (e.g., `withOpacity`, deprecated surfaces)

## Functional Wiring Summary

### Patients
- `PatientsPage` search, filter chips, FAB, and app-bar add button route to real navigation (`AppNavigation.toPatientCreate`). Pagination triggers via `_scrollController`.
- Detail (`patient_detail_page.dart`) actions (edit, delete, call) invoke repository-backed methods; delete confirmation hooks to provider.
- TODO: insurance upload button shows toast “coming soon” (`PatientDetailPage._showComingSoon`).
- Insurance tab continues to surface read-only details while full policy/claim management now explicitly points users to the web admin experience (`lib/presentation/pages/insurance/insurance_page.dart`).

### Visits
- List tabs wired to provider filters; check-in/out/complete buttons call visit provider or offline queue.
- Visit detail actions (reschedule/cancel) route to dialogs; cancellation uses repository. Pending: export PDF buttons are placeholders with SnackBar.

### Inventory
- FAB opens add-item form; request buttons invoke repository calls with offline fallback.
- Adjust-stock dialog writes through provider. All main buttons hooked.
- Outstanding: “Export CSV” and analytics quick-actions still show coming-soon snackbar (`InventoryPage._showComingSoon`).

### Staff
- Directory filters and pagination run via staff provider. Availability toggle writes to repository.
- Detail page “Assign Shift” and “Download CV” still emit coming-soon snackbars.

### Marketing & Analytics
- Campaign/lead lists fetch from repository. Campaign creation icon is temporarily disabled until the backend workflow ships.
- Analytics tabs display cached/remote data; export buttons marked TODO.

### Messaging
- Conversation list + chat wired to new providers; send button enqueues offline messages; pending status displayed.
- Voice/video call, pin, mute, and delete actions are currently hidden to avoid placeholder snackbars.

### Settings/Auth & Misc
- Settings toggles persist via provider. Some advanced actions (data import/export) show coming-soon snackbars.
- Dashboard quick links route correctly.

## Layout & Analyzer Warnings
- Frequent use of `colorScheme.surfaceVariant.withOpacity(...)` and `.withOpacity` across cards (staff/visit widgets); analyzer flags deprecation. Recommend migrating to `surfaceContainer*` and `withValues()` once we tackle cleanup branch.
- Boxes in filter/search areas use fixed padding but generally responsive; no hard-coded heights found causing overflow.
- Marketing cards use long `SingleChildScrollView` chains; watch for performance but no immediate layout errors.
- Conversation/chat screens rely on `ListView.builder(reverse: true)`; ensure WorkManager sync keeps scroll manageable.

## Recommendations & Next Steps
1. Address outstanding placeholders: patient insurance upload, inventory CSV export, staff shift assignment/download CV, analytics exports.
2. Schedule a follow-up ticket for analyzer cleanup: replace `withOpacity`, remove unused imports, and address deprecated `surfaceVariant` references.
3. Consider adding widget/integration tests for messaging UI to catch regressions when offline queueing changes.
4. When implementing new flows (e.g., campaign creation), centralize feature flags/helpers to toggle visibility cleanly.
