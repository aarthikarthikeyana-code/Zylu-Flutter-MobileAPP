# Zylu Employee Management — Laravel Backend Architecture (`LARAVEL_BACKEND_ARCHITECTURE.md`)

## 1. Architectural Pattern
- **Framework**: PHP 8.2+ / Laravel 11 REST API
- **Pattern**: Thin Controllers + Form Requests + Domain Services + Repository Abstraction + API Resources
- **Source of Truth**: Laravel + MySQL is the authoritative source for employee records, dashboard counts, department reports, and green eligibility (`is_eligible_for_green_highlight`).

---

## 2. Proposed Laravel Project Structure (`backend/`)
```text
backend/
├── app/
│   ├── Exceptions/
│   │   └── Handler.php (or bootstrap/app.php API JSON exception rendering)
│   ├── Http/
│   │   ├── Controllers/Api/
│   │   │   ├── AuthController.php          # [PROPOSED] login, logout, profile
│   │   │   ├── DashboardController.php     # [PROPOSED] or EmployeeController@dashboard
│   │   │   ├── EmployeeController.php      # [DRAFT EXISTS] CRUD + search + filter + pagination
│   │   │   └── ReportController.php        # [PROPOSED] full-dataset department & tenure reports
│   │   ├── Middleware/
│   │   │   └── ForceJsonResponse.php       # [PROPOSED] ensures Accept: application/json on /api/*
│   │   ├── Requests/
│   │   │   ├── LoginRequest.php            # [PROPOSED]
│   │   │   ├── StoreEmployeeRequest.php    # [DRAFT EXISTS]
│   │   │   └── UpdateEmployeeRequest.php   # [DRAFT EXISTS]
│   │   └── Resources/
│   │       ├── EmployeeResource.php        # [DRAFT EXISTS]
│   │       └── UserResource.php            # [PROPOSED]
│   ├── Models/
│   │   ├── Department.php                  # [PROPOSED]
│   │   ├── Designation.php                 # [PROPOSED]
│   │   ├── Employee.php                    # [DRAFT EXISTS]
│   │   └── User.php                        # [PROPOSED] Sanctum HasApiTokens
│   ├── Repositories/
│   │   ├── Contracts/EmployeeRepositoryInterface.php  # [PROPOSED]
│   │   └── EloquentEmployeeRepository.php             # [PROPOSED]
│   └── Services/
│       └── EmployeeEligibilityService.php  # [DRAFT EXISTS] Carbon calendar-year logic
├── config/
│   └── cors.php                            # [DRAFT EXISTS]
├── database/
│   ├── migrations/
│   └── seeders/
├── routes/
│   └── api.php                             # [DRAFT EXISTS - partial]
└── tests/
    ├── Unit/EmployeeEligibilityServiceTest.php
    └── Feature/EmployeeApiTest.php
```

---

## 3. Layer Responsibilities
1. **Middleware (`ForceJsonResponse`, `auth:sanctum`, `HandleCors`)**:
   - Forces consistent JSON responses on `/api/*` even on `404`/`401`/`500`.
   - Protects employee endpoints via Laravel Sanctum Bearer tokens (when auth is enabled).
2. **Form Requests (`StoreEmployeeRequest`, `UpdateEmployeeRequest`, `LoginRequest`)**:
   - Validates input types, uniqueness (`employee_code`, `email`), phone regex, `joining_date <= today`, and `employment_status` (`Active` / `Inactive`).
3. **Services (`EmployeeEligibilityService`)**:
   - Centralizes exact completed calendar-year calculation using `Carbon`:
     - `joining_date->startOfDay()->diffInYears($now->startOfDay())` (accounts for leap years and exact anniversary dates; never 365-day division).
     - `isEligibleForGreenHighlight`: `employment_status === 'Active' && experienceYears > 5` (`== 5` returns `false`; `Inactive` always returns `false`).
4. **Repositories (`EloquentEmployeeRepository`)**:
   - Encapsulates MySQL queries for search (`full_name`, `employee_code`), status/eligibility filtering, pagination, and aggregated dashboard/report queries.
5. **API Resources (`EmployeeResource`)**:
   - Formats consistent JSON output including dynamically computed `experience_years`, `experience_display`, and `is_eligible_for_green_highlight`.
6. **Exception Handling**:
   - Maps `ModelNotFoundException` → `404`, `ValidationException` → `422`, `AuthenticationException` → `401`, and `QueryException`/`Throwable` → safe `500` without leaking SQL/stack traces.
