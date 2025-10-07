# Mobile RBAC Overview

_Last updated: 2025-10-08_

This note captures how role-based access control works in the Flutter mobile app today so it stays aligned with the web management console.

## 1. Data the app receives

Every authentication response (`/login` and `/me`) returns:
- `roles`: array of string role slugs (e.g. `super-admin`, `doctor`, `patient`).
- `permissions`: granular abilities granted to the user.
- `modules`: list of `ModuleAccess` payloads describing feature areas (keys like `dashboards`, `clinical`, `communication`).
- Optional `staff` metadata (position, department) used to differentiate clinicians.

The response is parsed into domain entities by `AuthRepositoryImpl` ➜ `UserModel` ➜ `User` (`lib/data/models/user_model.dart`, `lib/domain/entities/user.dart`).

## 2. Persona classification

`MobileAccessControl` (`lib/core/access/mobile_access_control.dart`) analyses the user payload and classifies the user into a `MobilePersona`:
- `superAdmin` – elevated, full module access.
- `doctor`, `nurse` – clinicians inferred from roles, modules, or staff position.
- `patient` – self-service users.
- `unsupported` – anything that does not map to a mobile persona (app access denied).

`mobilePersonaProvider` (`lib/presentation/providers/persona_provider.dart`) exposes that persona via Riverpod. If the persona resolves to `unsupported`, `mobileAccessAllowedProvider` blocks app access entirely.

## 3. Day-to-day gating in the UI

Screens and providers consult the persona/modules before rendering:

| Area | Files | Behaviour |
| ---- | ----- | --------- |
| Navigation hub | `lib/presentation/pages/home/home_page.dart` | Builds different tiles per persona and checks `_canViewModule` against the module list. |
| Visits | `lib/presentation/pages/visits/*` | Patients see read-only visits; clinicians/admins can check-in/out. FABs/actions are hidden when persona is `patient`. |
| Patients | `lib/presentation/providers/patient_provider.dart` | Filters data and hides controls unless persona permits. |
| Staff | `lib/presentation/pages/staff/*` | Only personas with `staff-ops` module see staff management. |
| Messaging | `lib/presentation/pages/messages/*` | Always respects persona but derives actual abilities from permissions (e.g. composing messages requires communication module). |

Providers often branch on persona to decide which repository method to call, guaranteeing doctors only fetch their assigned entities while admins can see global lists.

## 4. Keeping it in sync with the web

Because all web-managed roles/permissions/modules are sent down in the auth payload, any change you make in the web user-management screens automatically reflects in mobile on the next login/refresh. No separate mobile configuration is required.

## 5. Adding new features safely

When introducing a new module or screen:
1. Read the user persona with `ref.watch(mobilePersonaProvider)` or inspect `user.modules` directly.
2. Gate actions/UI with the relevant module key or permission string.
3. Consider falling back to `unsupported` persona for users missing essential modules so they cannot access the screen accidentally.

## 6. TODOs / enhancements

- Consolidate repeated persona/module checks into a reusable permission helper (`PermissionService`) for cleaner widgets.
- Surface UX feedback (lock icons, tooltips) when a user lacks access—see upcoming implementation task.
- Extend automated tests to cover every persona’s navigation path so regressions are caught in CI.

