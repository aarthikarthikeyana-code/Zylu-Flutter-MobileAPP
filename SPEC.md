# Zylu Employee Management — System Specification (`SPEC.md`)

## 1. Overview
**Zylu Employee Management** is an Android-first mobile application built with **Flutter**, backed by a **PHP Laravel** REST API and a **MySQL** database.

### Critical Business Rule (Green Highlight)
- The application must display **all employees** (active and inactive).
- An employee must be highlighted **GREEN (`#16A34A`)** **only when both conditions are met**:
  1. Employment status is **Active** (`is_active == true`).
  2. **More than 5 completed calendar years** have passed since `joining_date` (`yearsOfService > 5`).
- **Boundary Rule**: Exactly 5 completed calendar years (`yearsOfService == 5`) must **NOT** qualify.
- **Calculation Rule**: Must use exact calendar-year/month/day comparison (accounting for leap years and exact anniversary dates), **never** an approximate `365`-day division.

---

## 2. Brand & Design System (Approved — Do Not Alter)
- **Background**: `#FFFFFF` (White)
- **Primary Typography / Headings**: `#111827` (Black / Deep Slate)
- **Secondary Text**: `#6B7280`
- **Secondary Surfaces**: `#F5F6F8` (Light grey)
- **Primary Accent**: `#E50914` (Zylu Red)
- **Eligible Highlight (Exclusive)**: `#16A34A` (Green) with `#E6F9ED` card tint and `#A7F3D0` border

---

## 3. Application Screens
1. **Splash Screen** (`lib/screens/splash_screen.dart`): Branded Zylu intro and animated loader.
2. **Dashboard** (`lib/screens/dashboard_screen.dart`): Greeting header, notifications sheet, 3D HQ hero card, 2×2 live statistics grid, and recent employees.
3. **Employee Directory** (`lib/screens/employee_directory_screen.dart`): Search, status/eligibility filters (`All`, `Active`, `Inactive`, `Eligible`), and green card highlighting.
4. **Employee Details** (`lib/screens/employee_details_screen.dart`): Full profile, tenure display, eligibility banner, `Edit`, `Delete`, and status toggle.
5. **Add / Edit Employee** (`lib/screens/add_employee_screen.dart`): Validated form for creating and updating employees.
6. **Reports** (`lib/screens/reports_screen.dart`): Active workforce rate, eligible count, and department breakdown.
7. **Profile** (`lib/screens/profile_screen.dart`): HR Admin workspace information.

---

## 4. Database & REST API Specification (PHP Laravel + MySQL)
- **Database**: MySQL 8.0+ (`zylu_employees` database)
- **Table `employees`**:
  - `id` (BIGINT UNSIGNED PK, AI)
  - `employee_code` (VARCHAR(20), UNIQUE, e.g., `EMP001`)
  - `name` (VARCHAR(255))
  - `email` (VARCHAR(255), UNIQUE)
  - `phone` (VARCHAR(30))
  - `designation` (VARCHAR(255))
  - `department` (VARCHAR(255))
  - `location` (VARCHAR(255))
  - `joining_date` (DATE)
  - `is_active` (BOOLEAN)
  - `avatar_variant` (TINYINT UNSIGNED)
  - `created_at`, `updated_at` (TIMESTAMP)
- **REST Endpoints (`/api/v1`)**:
  - `GET /employees` — list all employees (supports `search`, `status`, `eligible`)
  - `POST /employees` — create employee
  - `GET /employees/{employee}` — get single employee by `employee_code` or `id`
  - `PUT|PATCH /employees/{employee}` — update employee or toggle `is_active`
  - `DELETE /employees/{employee}` — delete employee
  - `GET /employees/stats` — return `total`, `active`, `inactive`, `eligible_green`
