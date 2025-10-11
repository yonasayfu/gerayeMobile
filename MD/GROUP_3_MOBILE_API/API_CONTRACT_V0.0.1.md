# Mobile API Contract — Release v0.0.1

Source of truth for the Flutter mobile client when consuming the Laravel Cloud API. All endpoints are prefixed with `/api/v1` and protected by Laravel Sanctum unless stated otherwise.

## Auth

| Method | Path | Auth | Description |
| ------ | ---- | ---- | ----------- |
| `POST` | `/login` | No | Exchange email/password for a Sanctum token.
| `POST` | `/logout` | Yes | Revoke the caller’s current token.

### `POST /login`
- **Body** (JSON): `{ "email": "user@example.com", "password": "secret" }`
- **Response 200**:
  ```json
  {
    "access_token": "token",
    "token_type": "Bearer",
    "abilities": ["patients.view"],
    "user": { "id": 1, "name": "Super Admin", "email": "admin@example.com", "roles": ["super-admin"] },
    "modules": [
      { "key": "patients", "label": "Patients", "description": "Manage patient roster", "access_level": "full" }
    ]
  }
  ```
- **Errors**: `401` with `{ "message": "Invalid login details" }` when credentials are wrong.

### `POST /logout`
- **Header**: `Authorization: Bearer {access_token}`.
- **Response 200**: `{ "message": "Logged out" }`.

## User

| Method | Path | Auth | Description |
| ------ | ---- | ---- | ----------- |
| `GET` | `/user` | Yes | Fetch profile of the signed-in user (roles, permissions, modules).
| `PATCH` | `/user` | Yes | Update profile name/email.
| `GET` | `/users` | Yes | List all users with roles and permissions (admin-only).

### `GET /user`
Returns `UserResource` plus `modules` array mirroring `/login` response.

### `PATCH /user`
- **Body**: optional `name`, `email` strings (max 255, email must be valid).
- **Response 200**: same shape as `GET /user` with updated fields.

### `GET /users`
- **Response 200**:
  ```json
  {
    "data": [
      {"id": 1, "name": "Super Admin", "email": "admin@example.com", "roles": ["super-admin"], "permissions": ["*"]}
    ]
  }
  ```

## Modules

| Method | Path | Auth | Description |
| ------ | ---- | ---- | ----------- |
| `GET` | `/modules` | Yes | Returns enabled modules for the signed-in user (`ModuleAccess::forUser`).
| `POST` | `/push-tokens` | Yes | Register/update device push token (FCM).
| `DELETE` | `/push-tokens` | Yes | Remove device push token on logout/uninstall.

Typical response:
```json
{
  "data": [
    { "key": "patients", "label": "Patients", "description": "Manage patient roster", "access_level": "full" }
  ]
}
```

### `POST /push-tokens`
- **Body**: `{ "token": "fcm-token", "platform": "android", "device_name": "Pixel 8" }`
- **Response 200**: `{ "data": { "id": 1, "token": "fcm-token", ... } }`

### `DELETE /push-tokens`
- **Body**: `{ "token": "fcm-token" }`
- **Response 204**: empty body

## Patients

| Method | Path | Auth | Description |
| ------ | ---- | ---- | ----------- |
| `GET` | `/patients` | Yes | Paginated list; supports filters via query params (see controller service logic).
| `POST` | `/patients` | Yes | Create a patient record.
| `GET` | `/patients/{id}` | Yes | Fetch a single patient.
| `PUT/PATCH` | `/patients/{id}` | Yes | Update patient fields.
| `DELETE` | `/patients/{id}` | Yes | Soft delete patient.
| `GET` | `/patients/me` | Yes | Returns patient profile linked to authenticated user.
| `PATCH` | `/patients/me` | Yes | Update self-service patient fields (phone, email, demographics).

### Shared payload Notes
- Required fields on `POST`: `full_name` plus optional contact/medical details. Controller fills defaults (status=`active`).
- Unique constraints: `email`, `phone_number`, `patient_code`.
- Pagination meta included: `current_page`, `per_page`, `total`, `has_more`.

### Example: `GET /patients`
```json
{
  "success": true,
  "data": {
    "patients": [ { "id": 10, "full_name": "Jane Doe", "status": "active", ... } ],
    "pagination": { "current_page": 1, "per_page": 15, "total": 2, "has_more": false }
  }
}
```

### Example: `POST /patients`
Request body (subset):
```json
{
  "full_name": "Jane Doe",
  "email": "jane@example.com",
  "phone_number": "+251900000000",
  "date_of_birth": "1990-05-07",
  "gender": "female"
}
```
Response `201`:
```json
{
  "success": true,
  "message": "Patient created successfully",
  "data": { "patient": { "id": 11, "full_name": "Jane Doe", ... } }
}
```

## Leave Requests

| Method | Path | Auth | Description |
| ------ | ---- | ---- | ----------- |
| `GET` | `/leave-requests/pending` | Yes | Returns pending leave requests for authenticated staff.

Response shape is controller-defined list of leave requests (extends current HR module).

## Version Notes
- **v0.0.1 scope**: Auth, User, Modules, Patients, Leave Requests.
- Planned additions (inventory, marketing, staff) will extend this document once their routes are re-enabled under `/api/v1`.

## Client Considerations
- All write routes expect JSON `Content-Type: application/json`.
- Sanctum token must be attached as `Bearer` authorization header.
- Error payloads follow `BaseApiController::errorResponse` format:
  ```json
  { "success": false, "message": "Error details", "errors": { "field": ["Validation message"] } }
  ```
- Network timeouts: match `AppConstants` (30s connect/receive).

## Change Log
- **2025-02-24**: Initial contract extracted from current Laravel routes.
