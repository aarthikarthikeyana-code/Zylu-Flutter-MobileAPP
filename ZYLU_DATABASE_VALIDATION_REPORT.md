# Zylu Employee Management — Database Validation Report (`ZYLU_DATABASE_VALIDATION_REPORT.md`)

## 1. MySQL Environment Status
- **MySQL Server**: **Not Installed / Not Running** on this Windows machine.
- **Database Name**: `zylu_employee_management` (configured in `backend/.env.example`, not created in a live MySQL instance).

## 2. Schema & Migration Validation (Static Review)

| ID | Check | Expected | Actual Status | Status | File |
|----|-------|----------|---------------|--------|------|
| DB-01 | `users` table migration | PK `id`, unique `email`, hashed `password`, `role` enum | Implemented in migration; not executed | **NOT TESTED** | `backend/database/migrations/2026_01_01_000000_create_users_table.php` |
| DB-02 | `departments` & `designations` tables | Unique `name` / `title`, `id` PK | Implemented in migration; not executed | **NOT TESTED** | `backend/database/migrations/2026_01_01_000001_create_employees_table.php` |
| DB-03 | `employees` FKs & constraints | `department_id` & `designation_id` (`ON DELETE RESTRICT`), unique `employee_code` & `email`, indexes | Implemented in migration; not executed | **NOT TESTED** | `backend/database/migrations/2026_01_01_000001_create_employees_table.php` |
| DB-04 | Seeder dataset (10 employees + admin) | Covers `>5`, `==5`, `<5` Active & Inactive cases | Implemented in `EmployeeSeeder`; not executed | **NOT TESTED** | `backend/database/seeders/EmployeeSeeder.php` |
| DB-05 | No stored eligibility columns | `experience_years` and `is_eligible_for_green_highlight` computed dynamically | Verified absent from `employees` migration | **PASS (Static)** | `backend/app/Services/EmployeeEligibilityService.php` |
