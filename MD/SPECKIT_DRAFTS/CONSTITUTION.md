# Project Constitution (Geraye Healthcare)

Date: 2025-10-07

## Project Aim
Build and operate an Ethiopia‑context Home‑to‑Home care platform with web + mobile parity that:
- Coordinates caregiver visits (with GPS proof),
- Captures medical records and prescriptions,
- Manages inventory and insurance,
- Tracks marketing and partnerships,
- Delivers analytics for service volume, revenue/AR, and ROI.

## Guiding Principles
- Quality & DRY
  - Centralize shared logic (ExportableTrait, universal print templates)
  - DRY validation (BaseResourceRequest + rules per resource)
- UX Consistency
  - Standardized layouts and actions (create/edit patterns, print UX)
  - Consistent navigation IA mirrors user roles and modules
- Security & RBAC
  - Spatie permissions and policy checks across all actions
  - Module-based gating aligned with `AppSidebar.vue` groups
- Performance
  - p95 < 200ms target; indexes and materialized/reporting views
  - Background jobs/queues for heavy tasks
- Documentation-first
  - Living ROADMAP and DATABASE_SCHEMA delta sections
  - Explicit API contracts for web/mobile parity
- Testability
  - Contract tests for critical modules (patients, visits, messaging)
  - Regression tests for invoices (multi-visit totals, export/print)

## Decision-Making
- Prefer configuration over duplication
- Backward-compatible migrations where feasible
- Ship small, validate quickly, iterate

## Security Baselines
- Sanctum tokens, CORS, rate limits
- Principle of least privilege for roles
- Audit and error monitoring enabled in production

## Ethiopia‑Specific Guardrails
- Use Ethiopian Calendar Days and regional fields (region/woreda/kebele) where applicable
- Maintain bilingual fields where required (Amharic/English) for insurance/corporate
- Respect local privacy/security expectations for medical records

## Definition of Done
- Code + tests + docs updated
- Feature wired into navigation with correct RBAC
- Performance & accessibility checks passed
- Export/print via universal templates where applicable
- Mobile parity considered (sync, offline, push) for relevant features
