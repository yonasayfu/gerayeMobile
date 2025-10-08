# Spec — What & Why (Geraye Healthcare)

Date: 2025-10-07

## Project Aim (Geraye Healthcare)
Deliver a production-ready, Ethiopia‑context home‑to‑home healthcare platform that coordinates staff visits to patients’ homes, captures medical records, manages inventory and insurance, tracks marketing and partnerships, and provides analytics for operations and growth. Ensure web/mobile parity, secure messaging, and rigorous RBAC.

## Objectives (Why)
- Operational efficiency: caregiver scheduling, inventory supply, staff payouts
- Quality of care: structured visit workflows, medical docs/prescriptions, GPS proof-of-visit
- Growth: digital marketing ROI, campaigns/leads, partnerships and referrals
- Compliance & security: RBAC with Spatie, access policies, signed public links where required
- Decision support: service volume, revenue & AR, marketing ROI via DB views

## Scope (What)
- Patient Management: registration, Fayda ID, patient code, acquisition tracking
- Staff/HR: staff, availability, payouts, task delegations, leave requests
- Caregiver Assignments: link staff to patients, shift scheduling
- Visit Services: GPS check-in/out, costs, invoicing, service/assignment linking
- Medical Records: prescriptions, prescription items, medical documents
- Inventory: items, requests, transactions, maintenance, alerts
- Marketing: campaigns, metrics, leads, platforms, contents, budgets, tasks, analytics
- Events: events, recommendations, eligibility, staff assignments, broadcasts, participants
- Insurance: companies, policies, claims, corporate clients, Ethiopian calendar days
- Partnerships: partners, agreements, referrals, commissions, referral documents, shared invoices
- Messaging: 1:1 inbox, groups, attachments, pin/unpin, basic reactions
- Analytics/Reports: service_volume_view, revenue_ar_view, marketing_roi_view

## Out-of-Scope (Now)
- Third-party insurance claim submission automation (queued for later)
- Full telemedicine/video visits (basic consultation placeholder only)
- Advanced AI diagnostics; keep to analytics and automations

## Users & Roles
- Super Admin, Admin, CEO/COO
- Staff (caregivers) with staff tools and “My” pages
- Read-only stakeholders (reports)

## Measurable Outcomes
- p95 API latency < 200ms; 99.9% uptime
- UI consistency ≥ 95% across core modules (web), ≥ 95% across mobile screens
- Export/print parity across major entities via universal templates
- Mobile parity for Patients, Visits, Messaging primary flows
- Successful completion of 2‑week polish plan and go‑live checklist

## Dependencies
- Laravel, Vue (Inertia), PostgreSQL, Redis
- Sanctum, Spatie Permissions
- Flutter mobile stack (Riverpod, Dio, go_router)

## Risks & Mitigations
- Data integrity across multi-visit invoices → migrations + tests
- RBAC misconfig → matrix review and policy tests
- Performance regressions → indexes, views, monitoring

## Ethiopia‑Specific Considerations
- Ethiopian Calendar Days tracked in DB; localized labels (Amharic fields on insurance/corporate)
- Regional fields: region, woreda, kebele where applicable
- Multi-language readiness (Amharic/English) in marketing and insurance modules

## Integration Points (Code References)
- Sidebar IA and module gating: `resources/js/components/AppSidebar.vue`
- Web routes and dashboards: `routes/web.php`
- Export/print universal templates: `resources/views/print/universal-report.blade.php`, `resources/views/print/universal-single-record.blade.php`
- DRY validation architecture: `DRY_VALIDATION_ARCHITECTURE.md`
- Web/Mobile integration: `WEB_MOBILE_INTEGRATION_GUIDE.md`, `mobile_project_handbook.md`
- Roadmap and schema deltas: `GROUP_1_CORE_DOCS/PROJECT_ROADMAP.md`, `GROUP_1_CORE_DOCS/DATABASE_SCHEMA.md`

## Module Inventory & Status (Snapshot)
- Patients, Staff/HR, Inventory, Marketing, Events, Insurance, Partnerships, Messaging — Implemented
- Visit Services — Implemented with GPS and invoicing hooks
- Reporting — Implemented via DB views and routes
- Mobile — Patterns documented; parity in core flows is the target for this release
