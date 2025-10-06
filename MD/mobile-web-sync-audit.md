# Mobile-Web Sync Audit Report
**Date:** 2025-10-04  
**Purpose:** Identify and resolve sync issues between mobile app and web backend

## Executive Summary
The mobile app is unable to sync patient data with the web backend due to several critical mismatches in API endpoints, data models, and response formats. Patient records created on mobile don't appear in the web app, and sync operations fail.

## Critical Findings

### 1. API Endpoint Mismatches

#### Mobile App Configuration
- **Base URL:** `http://10.0.2.2:8000` (Android emulator localhost)
- **API Path:** Conflicting definitions:
  - `ApiEndpoints.baseUrl`: `http://10.0.2.2:8000/api/v1` (hardcoded full path)
  - `AppConstants.apiBaseUrl`: `http://10.0.2.2:8000/api/v1` (constructed)
- **Patient endpoint:** Not explicitly defined in ApiEndpoints, falls back to generic paths

#### Web Backend Configuration
- **API Base:** `/api/v1` (Laravel routes)
- **Patient endpoints:**
  - GET `/api/v1/patients` (with pagination)
  - GET `/api/v1/patients/{id}`
  - POST `/api/v1/patients` (create - NOT IMPLEMENTED in API routes!)
  - PUT `/api/v1/patients/{id}` (update - NOT IMPLEMENTED in API routes!)
  - DELETE `/api/v1/patients/{id}` (delete - NOT IMPLEMENTED in API routes!)

**CRITICAL ISSUE:** The web API only exposes read-only patient endpoints for mobile. Create/update/delete operations are missing from routes/api.php.

### 2. Data Model Mismatches

#### Mobile PatientModel Fields
```dart
- id (int)
- full_name (String)
- email, phone_number, date_of_birth
- gender, address, city, state, country, postal_code
- emergency_contact_name/phone/relationship
- medical_history, allergies, current_medications
- insurance_provider/policy_number
- blood_type, height, weight
- lead_source, marketing_campaign_id, assigned_staff_id
- status, notes, created_at, updated_at
```

#### Web PatientResource Fields
```php
- id, patient_code, fayda_id
- full_name, date_of_birth, ethiopian_date_of_birth
- gender, address, phone_number, email
- emergency_contact (single field vs. mobile's 3 fields)
- source, geolocation
- registered_by_staff_id, registered_by_caregiver_id
- acquisition_source_id, marketing_campaign_id
- utm_campaign, utm_source, utm_medium
- lead_id, acquisition_cost, acquisition_date
- created_at, updated_at
```

**KEY DIFFERENCES:**
1. Mobile uses snake_case JSON keys, web expects some different field names
2. Mobile has separate emergency contact fields, web has single field
3. Web has additional fields: patient_code, fayda_id, ethiopian_date_of_birth, geolocation, UTM tracking
4. Mobile has fields web doesn't expect: insurance info, medical details, blood_type, height/weight

### 3. Response Format Issues

#### Mobile Expects
```json
{
  "success": true,
  "data": { patient object },
  "message": "Success message"
}
```

#### Web Returns (Laravel Resource)
```json
{
  "data": { patient object }
}
```

The mobile app's `ApiResponse<T>` wrapper expects success/message fields that standard Laravel Resources don't provide.

### 4. Authentication & Headers
- Mobile sends: `Authorization: Bearer {token}`
- Mobile expects: JSON responses with specific wrapper format
- Web backend: Sanctum authentication configured correctly

### 5. Missing Sync Infrastructure

#### Mobile Side Issues
- `SyncService` references non-existent endpoints (`/sync/changes`)
- Background sync tries to upload local changes but patient create/update endpoints don't exist
- Offline queue operations not properly integrated with patient operations

#### Web Side Issues
- No incremental sync endpoint (`/api/v1/sync/changes` is a stub returning empty data)
- No conflict resolution mechanism
- No sync timestamps or version tracking in patient model

### 6. Additional Module Observations *(Oct 05, 2025 refresh)*

- **Mock-driven Patients UI:** `lib/presentation/pages/patients/patients_page.dart:104` renders hard-coded sample data and never reads from any provider. Even after wiring up real APIs, the page will continue to display mock records until the list is connected to `PatientRepository` or another live data source.
- **Broken Patient Domain Layer:** `lib/domain/repositories/patient_repository.dart:5` depends on a `Patient` entity that does not exist. This causes analyzer/build failures and prevents the patient form from working even if the API were correct.
- **Undefined API Endpoint Constants:** `lib/data/datasources/patient_remote_datasource.dart:24` calls `ApiEndpoints.patients`, but `lib/core/constants/api_endpoints.dart` never defines that constant. Any attempt to compile the app with this data source results in a `getter 'patients' isn't defined` error.
- **Visit Services Endpoint Drift:** The mobile client expects `GET /visit-services` and `PUT /visit-services/{id}` (`lib/data/datasources/healthcare_api_service.dart:58`), while the backend only exposes `GET /visit-services/my-schedule` and `PATCH /visit-services/{visitService}` (`routes/api.php:79`). There is no `GET /visit-services/{id}` or `/complete` endpoint on the server, so the mobile provider will fail for detail and completion flows.
- **Inconsistent Response Wrappers:** Several Laravel controllers (e.g., `PatientController`, `VisitServiceController`) return raw `JsonResource` responses without the `{ success, data, message }` envelope expected by `lib/data/models/api_response_model.dart:13`. Other controllers (Marketing, Insurance) do wrap responses via `BaseApiController`. The mix forces the client to special-case parsing per module.
- **Sync Scope Limited to Messaging:** `lib/core/sync/sync_service.dart:302` only applies downloaded changes for `users`, `conversations`, and `messages`. Critical healthcare entities (patients, staff, visits, inventory) are ignored, so even a working `/sync/changes` endpoint would not populate local tables for these modules.

## Root Causes

1. **Incomplete API Implementation:** The web backend's API was built primarily for read operations. Write operations for mobile were never implemented.

2. **Model Evolution Divergence:** Mobile and web patient models evolved separately without coordination.

3. **Different Storage Assumptions:** Mobile assumes it can create patients locally, web assumes all patients are created through web interface.

4. **Response Format Mismatch:** Mobile expects wrapped responses, web uses standard Laravel Resources.

## Action Plan

### Phase 1: Immediate Fixes (Enable Basic CRUD)

#### 1.1 Add Missing API Endpoints (Web - routes/api.php)
```php
// After line 70, add:
Route::post('/patients', [PatientController::class, 'store'])
    ->middleware('permission:create patients');
Route::patch('/patients/{patient}', [PatientController::class, 'update'])
    ->middleware('permission:edit patients');
Route::delete('/patients/{patient}', [PatientController::class, 'destroy'])
    ->middleware('permission:delete patients');
```

#### 1.2 Implement API Methods (Web - PatientController)
```php
public function store(Request $request) {
    $validated = $request->validate([
        'full_name' => 'required|string',
        'email' => 'nullable|email',
        'phone_number' => 'nullable|string',
        // Add other validations
    ]);
    
    $patient = Patient::create($validated);
    return new PatientResource($patient);
}

public function update(Request $request, Patient $patient) {
    $validated = $request->validate([
        'full_name' => 'string',
        // Add other validations
    ]);
    
    $patient->update($validated);
    return new PatientResource($patient);
}

public function destroy(Patient $patient) {
    $patient->delete();
    return response()->json(['message' => 'Patient deleted']);
}
```

#### 1.3 Fix Response Wrapper (Web - Create ApiResource wrapper)
```php
// app/Http/Resources/ApiResponse.php
class ApiResponse {
    public static function success($data, $message = 'Success') {
        return [
            'success' => true,
            'data' => $data,
            'message' => $message
        ];
    }
}
```

### Phase 2: Field Alignment

#### 2.1 Create Migration (Web) to Add Mobile Fields
```sql
ALTER TABLE patients ADD COLUMN IF NOT EXISTS blood_type VARCHAR(10);
ALTER TABLE patients ADD COLUMN IF NOT EXISTS height DECIMAL(5,2);
ALTER TABLE patients ADD COLUMN IF NOT EXISTS weight DECIMAL(5,2);
ALTER TABLE patients ADD COLUMN IF NOT EXISTS emergency_contact_name VARCHAR(255);
ALTER TABLE patients ADD COLUMN IF NOT EXISTS emergency_contact_phone VARCHAR(50);
ALTER TABLE patients ADD COLUMN IF NOT EXISTS emergency_contact_relationship VARCHAR(100);
ALTER TABLE patients ADD COLUMN IF NOT EXISTS medical_history TEXT;
ALTER TABLE patients ADD COLUMN IF NOT EXISTS allergies TEXT;
ALTER TABLE patients ADD COLUMN IF NOT EXISTS current_medications TEXT;
ALTER TABLE patients ADD COLUMN IF NOT EXISTS insurance_provider VARCHAR(255);
ALTER TABLE patients ADD COLUMN IF NOT EXISTS insurance_policy_number VARCHAR(100);
```

#### 2.2 Update Mobile Model Mappings
Add missing web fields to mobile PatientModel:
- patient_code (String?)
- fayda_id (String?)
- ethiopian_date_of_birth (String?)
- geolocation (String?)

### Phase 3: Implement Proper Sync

#### 3.1 Web - Create Sync Controller
```php
// app/Http/Controllers/Api/V1/SyncController.php
class SyncController {
    public function changes(Request $request) {
        $since = $request->input('since');
        
        $patients = Patient::where('updated_at', '>', $since)
            ->get();
            
        return response()->json([
            'data' => [
                'patients' => PatientResource::collection($patients),
            ],
            'meta' => [
                'since' => $since,
                'generated_at' => now()->toIso8601String(),
            ]
        ]);
    }
}
```

#### 3.2 Mobile - Fix Sync Operations
Update `lib/core/sync/sync_service.dart`:
- Map patient sync operations to actual endpoints
- Handle proper response format
- Add retry logic for failures

### Phase 4: Environment Configuration

#### 4.1 Mobile - Dynamic Base URL
```dart
// lib/core/constants/app_constants.dart
class AppConstants {
  static String get baseUrl {
    if (Platform.isAndroid) {
      return const String.fromEnvironment('API_URL', 
        defaultValue: 'http://10.0.2.2:8000');
    } else if (Platform.isIOS) {
      return const String.fromEnvironment('API_URL', 
        defaultValue: 'http://localhost:8000');
    }
    return const String.fromEnvironment('API_URL', 
      defaultValue: 'http://localhost:8000');
  }
}
```

### Phase 5: Client Data Layer Corrections

1. **Wire real patient lists:** Replace the mock list in `PatientsPage` with a `patientsProvider` that reads from `PatientRepository`, handles pagination, and exposes loading/error UI states.
2. **Introduce missing patient domain model:** Add `lib/domain/entities/patient.dart` (mirroring the backend resource) and update `PatientRepository`/`PatientModel` mappings to keep domain and data layers in sync.
3. **Stabilize endpoint constants:** Extend `ApiEndpoints` with strongly typed paths (`patients`, `visitServices`, etc.) and refactor all direct string usages to prevent regressions.
4. **Align visit service methods:** Update the mobile repository to call the server-supported routes (`/visit-services/my-schedule`, `PATCH` for updates) and coordinate with the backend team on whether detail/complete endpoints should be added or the mobile app should adjust expectations.
5. **Normalize response parsing:** Add a small adapter in `DioClient` (or per-repository) to wrap bare Laravel `JsonResource` payloads into the `{ success, data, message }` structure so the rest of the client can remain consistent.
6. **Expand sync coverage:** Define the tables and mappers required for patients, staff, visits, inventory, and marketing modules, then extend `_applyServerChanges` / `_syncLocalChangesToServer` to include them.

#### 4.2 Local Development Setup
For local PostgreSQL development:
1. Ensure both mobile and web connect to same database
2. Web `.env`: `DB_CONNECTION=pgsql`, `DB_HOST=127.0.0.1`
3. Mobile: Use `10.0.2.2:8000` for Android emulator
4. Mobile: Use computer's IP address for physical devices

## Testing Checklist

- [ ] Web API endpoints respond to POST/PUT/DELETE for patients
- [ ] Mobile can create patient and see it in web app
- [ ] Web-created patients appear in mobile app
- [ ] Field mappings work correctly (no null errors)
- [ ] Sync service pulls incremental updates
- [ ] Offline changes queue and sync when online
- [ ] Response formats match expected structure

## Long-term Recommendations

1. **API Versioning:** Implement proper API versioning strategy
2. **OpenAPI/Swagger:** Document API with OpenAPI specification
3. **DTO Validation:** Use DTOs for consistent data transfer
4. **Integration Tests:** Add API integration test suite
5. **Sync Strategy:** Implement proper CRDT or operational transformation for conflict resolution
6. **Field Parity:** Maintain a shared schema definition between mobile and web

## Immediate Next Steps

1. **Web Team:** Implement missing CRUD endpoints in PatientController
2. **Mobile Team:** Update API endpoints to use consistent paths
3. **Both Teams:** Test create/read/update/delete operations end-to-end
4. **DevOps:** Set up proper environment variables for API URLs

## Contact for Questions
- Mobile sync issues: Check `lib/core/sync/sync_service.dart`
- Web API issues: Check `app/Http/Controllers/Api/V1/PatientController.php`
- Database schema: Check `database/migrations/*_create_patients_table.php`
