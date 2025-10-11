# Mobile Navigation Map — Release v0.0.1

## Personas
| Persona | Notes | Landing Experience |
|---------|-------|--------------------|
| Super Admin | Full system access | Home grid with all admin tiles (dashboards, staff, tasking, marketing, inventory, financial, insurance, messaging, settings). |
| Executive (CEO/COO/Admin) | Strategic oversight | Dashboards, patients (view), staff roster, assignments, marketing, financials, insurance, comms. |
| Clinician (Doctor/Nurse) | Care delivery | Visits, patients, assignments, dashboards (overview), comms. |
| Staff (non-clinical) | Ops support | Assignments, visits, inventory, patients (read), comms. |
| Patient | Self-service | My visits, documents, invoices, messaging, profile/settings. |

## Top-level Routes
```text
/                    -> Splash (redirect logic in routerProvider)
/login               -> Login screen
/register            -> Registration flow (optional)
/home                -> Persona-based feature grid
/dashboard           -> Analytics dashboard
/patients            -> Patients list
/patients/:id        -> Patient detail
/patients/create     -> Patient form (authorized roles only)
/visits              -> Visits list
/visits/:id          -> Visit detail
/visits/:id/check-in -> Check-in workflow
/visits/:id/check-out-> Check-out workflow
/staff               -> Staff list
/staff/:id           -> Staff detail
/messages            -> Conversation hub
/messages/chat/:id   -> Direct chat view
/notifications       -> Notification center
/documents           -> Patient documents (patient persona)
/my-invoices         -> Patient invoices (patient persona)
/inventory           -> Inventory module
/insurance           -> Insurance module
/marketing           -> Marketing module
/profile             -> Profile & account management
/settings            -> Settings screen
/scanner             -> QR/Barcode scanner
/unsupported-role    -> Fallback for personas without mobile modules
```

## Flow Overview
1. **Authentication**
   - Launch → Splash decides (auth vs unauth). If user lacks mobile modules (`MobilePersona.unsupported`), redirect to `/unsupported-role`.
   - Login success triggers `/home`.

2. **Home (Feature Grid)**
   - Uses `FeatureRegistry` to fetch persona-appropriate tiles.
   - Quick actions = first three features.
   - Grid taps push the corresponding route (via `AppNavigation` helpers).

3. **Module Navigation**
   - **Patients**: super-admin/executive/clinician/staff see roster; patient persona accesses `/patients/me` via API and limited UI.
   - **Visits**: clinicians/staff manage schedule; patient persona sees visit history.
   - **Staff**: admins/executives review roster; staff persona doesn’t see tile.
   - **Assignments**: tasking list (doctor/nurse/staff).
   - **Inventory/Marketing/Financial/Insurance**: executive/admin modules.
   - **Communications**: messages + notifications accessible to all personas with `communication` module.
   - **Self-service**: patient persona features (documents, invoices, profile, settings).

4. **Guards & Redirects**
   - Shared `mobilePersonaProvider` + `FeatureRegistry` ensure tile-level gating.
   - Router redirect handles:
     * unauthenticated → `/login`
     * authenticated but unsupported persona → `/unsupported-role`
     * module-level guard (if persona hits URL they lack permissions for) → `/home`

5. **Settings + Theme**
   - `/settings` allows theme mode (system/light/dark) and brand theme selection (Geraye vs partner).
   - `themeTokensProvider` updates MaterialApp themes on selection.

## Future Hooks
- Add sections to this doc when new modules (e.g., Telehealth, Care Plans, Billing) gain mobile support—ensure FeatureRegistry + backend module keys align.
- For white-label builds, create persona-specific variants by subclassing FeatureRegistry or providing an alternate list.

_Last updated: 2025-02-24_
