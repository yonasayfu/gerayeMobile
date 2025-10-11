# Mobile Persona Audit — v0.0.1

Reference of how the Flutter client classifies users based on Laravel roles/modules after the environment refactor.

## Persona Mapping
| Laravel Role(s) | Mobile Persona | Module Highlights |
|-----------------|----------------|-------------------|
| `super-admin` | `superAdmin` | Full module grid (dashboards, patients, staff, tasking, marketing, inventory, financial, insurance, messaging). |
| `ceo`, `coo`, `admin` | `executive` | Dashboards, staff overview, patient roster (view), tasking overview, marketing, financials, insurance, communications. |
| `doctor` or staff position contains “doctor” | `doctor` | Visits, patient roster, assignments, messaging, profile/settings. |
| `nurse` or staff position contains “nurse” | `nurse` | Same clinician shell as doctor but copy and icons emphasize care coordination. |
| `staff` (non-clinical) | `staff` | Assignments, visits (if enabled), inventory, patient caseload, communications, profile. |
| `patient` | `patient` | My visits, documents, invoices, messaging, self-service profile. |
| Others without mobile modules | `unsupported` | Redirected to the unsupported-role screen. |

## Guard Rules
- `mobilePersonaProvider` uses `ModuleAccess::forUser()` payload to infer persona.
- Executive detection checks for `ceo`, `coo`, `admin` roles or access to admin-heavy modules (dashboards, marketing, financial, partnerships, insurance).
- Staff detection falls back to `staff` role or modules (`inventory`, `tasking`, `staff-ops`).
- Clinician fallback kicks in when modules expose `clinical` or tasking permissions even if role is generic.
- Patients are only tagged when no admin modules exist and modules focus on communications/self endpoints.

## QA Notes
- Super admin, executive, staff personas verified in-app (nav grid reflects `ModuleAccess` definitions).
- CEO users surface the executive dashboard cards instead of seeing the unsupported screen.
- Staff accounts without clinical modules now land on the staff shell rather than being rejected.
- Additional roles (doctor, nurse, patient) retain previous behavior.

Update this audit whenever new roles/modules gain mobile support.
