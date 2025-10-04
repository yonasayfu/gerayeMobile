# Geraye Healthcare Demo Credentials

The seeded database (via `php artisan migrate:fresh --seed`) creates consistent accounts for both the Laravel web dashboard and the Flutter mobile app.

## Web & Mobile Super Admin
- Email: `superadmin@gerayehealthcare.com`
- Password: `SuperAdmin123!`
- Role: `super-admin`
- Access: Full platform access across all modules.

A legacy super admin used for older web flows is also seeded:
- Email: `superadmin@geraye.com`
- Password: `SuperAdmin123!`

## Core Staff Accounts
| Role | Email | Password | Notes |
| --- | --- | --- | --- |
| Administrator | `admin@gerayehealthcare.com` | `password` | Full admin privileges (non-super). |
| CEO | `ceo@gerayehealthcare.com` | `password` | Executive dashboard focus. |
| COO | `coo@gerayehealthcare.com` | `password` | Operations management. |
| Doctor | `doctor@gerayehealthcare.com` | `password` | Clinician mobile/web persona. |
| Nurse | `nurse@gerayehealthcare.com` | `password` | Nursing staff persona. |
| Staff | `staff@gerayehealthcare.com` | `password` | General staff access. |
| Guest | `guest@gerayehealthcare.com` | `password` | Minimal permissions. |

Legacy admin fallback for compatibility:
- Email: `admin@geraye.com`
- Password: `password`

## Environment Overrides
The following `.env` variables control these seed passwords:
```
TEST_SUPERADMIN_PASSWORD=SuperAdmin123!
TEST_USER_PASSWORD=password
```
Adjust them before running `php artisan migrate:fresh --seed` to customize credentials. After changing them, reseed and reinstall the mobile app (to clear secure storage) so both clients use the new passwords.

## Usage Notes
- All accounts above are present in both the API (consumed by mobile) and the web app after seeding.
- Change passwords in production environments; these values are only for local/demo setups.
- When deploying, ensure the mobile app points to the correct API base URL and that the database contains matching user records.
