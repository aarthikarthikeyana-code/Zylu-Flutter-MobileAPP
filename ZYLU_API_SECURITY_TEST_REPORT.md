# Zylu Employee Management — API & Security Test Report (`ZYLU_API_SECURITY_TEST_REPORT.md`)

## 1. Automated Mocked API & Security Checks (`flutter test`)

| ID | Scenario | Expected Result | Actual Result | Status | Source File |
|----|----------|-----------------|---------------|--------|-------------|
| SEC-01 | Laravel `422` duplicate/validation error parsing | `ApiException.fieldErrors` captures server validation messages | Verified with `MockClient` in `employee_test.dart` | **PASS** | `lib/services/employee_api_service.dart` |
| SEC-02 | Backend `is_eligible_for_green_highlight` authority | Flutter uses backend eligibility flag when provided | Verified in `employee_test.dart` | **PASS** | `lib/models/employee.dart` |
| SEC-03 | Offline / server unreachable handling | Falls back cleanly to local dataset without crashing | Implemented in `EmployeeStore`; verified in unit logic | **PASS** | `lib/state/employee_store.dart` |
| SEC-04 | Unauthorized `401` on `/api/employees` without Sanctum token | Laravel returns `401 Unauthenticated` | Written in `EmployeeApiTest`; PHP not installed | **NOT TESTED** | `backend/routes/api.php`, `backend/tests/Feature/EmployeeApiTest.php` |
| SEC-05 | Password hashing & `.env` credential isolation | Passwords hashed via `Hash::make`; `.env` not committed | Verified in `EmployeeSeeder.php` & `.gitignore` | **PASS (Static)** | `backend/database/seeders/EmployeeSeeder.php` |
| SEC-06 | Live `POST /api/login`, `POST /api/logout`, `GET /api/profile` | Token issued, validated, and revoked on logout | PHP/MySQL not installed locally | **NOT TESTED** | `backend/app/Http/Controllers/Api/AuthController.php` |

## 2. Identified Security Note
- `lib/screens/login_screen.dart` still includes a local fallback check (`demoEmail` / `demoPassword`) when the Laravel backend is unreachable. For production release, disable local credential fallback once Laravel Sanctum is deployed.
