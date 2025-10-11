# Unified Seed Dataset Overview

This dataset keeps the Laravel API and Flutter mobile client in sync. Each module now receives a coherent batch of demo records (≥5) so screens, KPIs, and sync jobs have meaningful data.

## Modules Populated
- **RBAC & Users** – Core personas (super admin, executives, doctor, nurse, field staff, patient, guest) with verified accounts and role-specific permissions.
- **Clinical Operations** – Services catalog, caregiver assignments, visit services, medical visits, documents, and prescriptions ready for the mobile clinical flows.
- **Tasking & Productivity** – Delegated care tasks plus personal “My Day” tasks and subtasks for analytics of workload distribution.
- **Communication** – Direct conversations, five collaboration groups with messages, and notification preferences per user.
- **Inventory & Assets** – Suppliers, item assignments (staff + patient), requests, transactions, maintenance records, and operational alerts.
- **Financials** – Patient invoices with line items, visit-backed billing, and staff payout batches referencing visit services.
- **Marketing & Growth** – Five active campaigns with budgets, tasks, content, metrics, and generated leads spanning all primary channels.
- **Insurance** – Insurance companies, corporate clients, policies, employee coverages, and claims tied back to demo patients.
- **Partnerships & Referrals** – Partner records with agreements, commissions, engagements, referrals, documents, and shared invoices.
- **Events & Outreach** – Community events, participants, staff assignments, broadcasts, recommendations, and Ethiopian calendar entries.

## Default Demo Accounts
| Persona / Role | Email | Password | Notes |
| --- | --- | --- | --- |
| Super Admin | `superadmin@gerayehealthcare.com` | `SuperAdmin123!` | Full platform access across all modules. |
| CEO | `ceo@gerayehealthcare.com` | `password` | Executive dashboards and reporting. |
| COO | `coo@gerayehealthcare.com` | `password` | Operations oversight (staff, inventory, events). |
| Admin | `admin@gerayehealthcare.com` | `password` | High-privilege administrator (non-super). |
| Doctor | `doctor@gerayehealthcare.com` | `password` | Clinical lead persona for mobile + web. |
| Nurse | `nurse@gerayehealthcare.com` | `password` | Nursing persona with care coordination rights. |
| Staff | `staff@gerayehealthcare.com` | `password` | Field staff / general operations. |
| Patient | `patient@gerayehealthcare.com` | `password` | Patient-facing mobile access. |
| Guest | `guest@gerayehealthcare.com` | `password` | Minimal access for preview flows. |

**Legacy compatibility** (web-only fallbacks):
- `superadmin@geraye.com` / `SuperAdmin123!`
- `admin@geraye.com` / `password`

## Usage Notes
- Run `php artisan migrate:fresh --seed` (or `php artisan db:seed --class=UnifiedDemoDataSeeder`) after configuring your PostgreSQL credentials to install the dataset.
- Each module intentionally references the same core personas so the mobile app’s persona detection, module gates, and synced screens remain aligned with the backend.
- Medical, financial, and marketing records are interlinked, enabling dashboards, report exports, and persona-based journeys without additional manual setup.
