# Tasks — Execution Breakdown (Geraye Healthcare)

Date: 2025-10-07

## Milestone: Go-Live Readiness (2 Weeks)

### Workstream: UI Consistency (Web)
- Audit remaining pages for standard header/actions (no inline delete on edit, footer buttons aligned)
- Normalize search wrappers, pagination defaults, and list/table spacing
- Confirm universal print buttons and flows per entity

### Workstream: Invoices (Multi-Visit)
- Add export/print routes and configs for invoices and invoice_items
- Wire multi-visit selection UI; validate quantity rules
- Regression tests for totals, printing, and CSV export

### Workstream: API Contracts & Tests
- Patients: endpoints, request/response schema tests, pagination, filters
- Visit Services: GPS check-in/out, costs, assignment/service links
- Messaging: inbox, groups, attachments, pin/unpin

### Workstream: RBAC & Sidebar Gating
- Confirm backend module keys match `AppSidebar.vue` gate map
- Policy tests for sensitive controllers (invoices, insurance, patients)
- Remove duplicate links (Invoices only under Financial Management)

### Workstream: Ops & Monitoring
- ENV hardening (mail/SMS keys, Sanctum, CORS)
- Queues/scheduler setup; backups; log retention
- Error tracking + metrics dashboards

## Deliverables
- Passing test suite (contracts + regressions)
- Updated ROADMAP and SCHEMA deltas
- Spec Kit artifacts: constitution, spec, plan, tasks
- Release notes and go-live checklist validated
