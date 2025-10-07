# Geraye Healthcare Mobile Delivery Tracker

**Execution Mode:** Option A – Full Platform Delivery (API parity, mock replacement, sync, QA/deploy)  
**Target Timeline:** ~20 working days (4 weeks)  
**Updated:** 2025-10-05

## Phase A – API Parity (Goal: unblock mobile CRUD flows)

| Task | Owner | Status |
| --- | --- | --- |
| Expose patient CRUD routes (`routes/api.php`) with proper validation | Backend | ☑ 2025-10-05 |
| Expose staff CRUD routes and permissions | Backend | ☑ 2025-10-05 |
| Add inventory/insurance/emergency API endpoints required by mobile | Backend | ☑ 2025-10-05 |
| Standardize response wrapper (`success/data/message`) across patient/staff/visit controllers | Backend | ☑ 2025-10-05 |
| Flesh out `/sync/changes` to include patients, visits, staff, notifications | Backend | ☑ 2025-10-05 |
| Update `ApiEndpoints` constants and Retrofit interfaces to match new routes | Mobile | ☑ 2025-10-05 |
| Regenerate Retrofit clients (`*.g.dart`) and adjust repositories | Mobile | ☑ 2025-10-05 |
| Implement response adapter so `ApiResponse<T>` handles wrapped and raw resources | Mobile | ☑ 2025-10-05 |
| Manual E2E test: mobile patient create/update/delete visible in web admin | QA | ☐ |

## Phase B – Replace Mock Data (Goal: connect high-value screens)

| Module | Key Tasks | Status |
| --- | --- | --- |
| Patients | Replace mock list/detail with providers; add pagination; sync domain model | ☑ 2025-10-05 |
| Visits | Align status filters; connect list/detail actions to real API | ☑ 2025-10-05 |
| Inventory | Replace `_getMockInventoryItems()`; wire to repository; add loading/error UI | ☑ 2025-10-05 |
| Staff Directory | Implement pagination & permission handling; surface errors | ☑ 2025-10-05 |
| Marketing & Analytics | Replace mock dashboards; connect to analytics endpoints | ☑ 2025-10-05 |

## Phase C – Offline & Sync (Goal: reliable online/offline experience)

| Task | Status |
| --- | --- |
| Extend `SyncService` schema to patients/visits/staff/inventory | ☑ |
| Implement download/apply logic for new modules with conflict handling | ☑ |
| Harden background sync (WorkManager) to respect auth/network state | ☑ |
| Validate offline queue: enqueue, reconnect, confirm data reconciliation | ☑ 2025-10-07 |

## Phase D – QA & Deployment (Goal: production readiness)

| Task | Status |
| --- | --- |
| Build regression suite (auth, patient CRUD, visit scheduling, notifications) | ☑ 2025-10-08 (initial coverage) |
| Configure CI/CD (analyze/test/build for Flutter + Laravel) | ☑ 2025-10-08 (Flutter pipeline wired; backend runs in server repo) |
| Update `PRODUCTION_READINESS.md` with mobile release runbook | ☐ |
| Final regression pass + deploy to production environments | ☐ |

## Week-by-Week Checklist

- **Week 1:** Patient/staff CRUD, response wrappers, mobile client updates, E2E CRUD validation.
- **Week 2:** Replace mock data for patients, visits, inventory, staff, marketing.
- **Week 3:** Expand sync service, stabilize background tasks, offline/online smoke tests.
- **Week 4:** Automated tests, CI/CD pipeline, documentation updates, production deployment.

Mark tasks with `☑` when completed and add date/notes if useful.
