# API Testing Report (`API_TESTING_REPORT.md`)

## 1. Written Automated Laravel Tests
- **Unit Tests**: `backend/tests/Unit/EmployeeEligibilityServiceTest.php`
  - Active 6 completed years (`2020-12-22` on frozen `2026-12-22`) → Eligible (`true`)
  - Active exactly 5 completed years (`2021-12-22`) → Not Eligible (`false`)
  - Active < 5 years (`2024-02-12`) → Not Eligible (`false`)
  - Inactive > 5 years (`2018-09-05`) → Not Eligible (`false`)
- **Feature Tests**: `backend/tests/Feature/EmployeeApiTest.php`
  - Unauthenticated `401` check, `POST /api/login`, `GET /api/profile`, `POST /api/logout`
  - `POST /api/employees` missing fields (`422`), valid creation (`201`), duplicate `employee_code`/`email` (`422`)
  - `GET /api/employees` search, `status=Inactive`, `eligible=true`, `GET /api/dashboard`, `GET /api/reports`, `PUT /api/employees/{id}`, `DELETE /api/employees/{id}`

## 2. Actual Execution Status
- **NOT EXECUTED**: PHP (`php`) and Composer (`composer`) are not installed on this Windows machine, so `php artisan test` and live HTTP endpoint requests (`curl` / Postman against `localhost:8000`) could **not** be executed.
- All test results remain **PENDING EXECUTION** until PHP 8.2+, Composer, and MySQL 8.0+ are installed.
