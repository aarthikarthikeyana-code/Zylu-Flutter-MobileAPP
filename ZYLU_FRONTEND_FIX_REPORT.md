# Zylu Employee Management — Frontend Bug Fix & Stabilization Report (`ZYLU_FRONTEND_FIX_REPORT.md`)

## 1. Identified Bugs (From Audit & QA Report)
1. **BUG-01 (High — Offline/Standalone Resilience)**: When the Laravel API was unreachable on the Android device, `EmployeeStore` cleared/left `_employees` empty and displayed `0` for all Dashboard stats and `"No employees added yet."`.
2. **BUG-02 (Medium — Joining Date Inline Validation)**: `AddEmployeeScreen` validated `Joining Date` only via a `SnackBar` inside `_save()` rather than an inline `FormField` error.
3. **BUG-03 (Low — Reports Pagination Clarity)**: `ReportsScreen` aggregated `deptCounts` from `store.allEmployees` without noting when pagination is active.

---

## 2. Corrections Performed
1. **Offline Fallback & Calendar-Year Parity (`lib/models/employee.dart`, `lib/state/employee_store.dart`)**:
   - Restored exact calendar-year `yearsOfService()` and `isEligibleForGreenHighlight()` in `Employee` for offline/local records (checking year, month, and day—no 365-day approximation; `== 5` years and `Inactive` never qualify), while still deferring to the backend's `is_eligible_for_green_highlight` whenever API data is present.
   - Updated `EmployeeStore` so connection failures (`statusCode == null`) fall back seamlessly to a 10-employee offline dataset (`EMP001`–`EMP010`) and support full local Add (with duplicate `employee_code` / `email` checks), Edit, Delete, Toggle Status, Search, Filters, and Dashboard stats.
2. **Inline Form Validation (`lib/screens/add_employee_screen.dart`)**:
   - Wrapped `Joining Date` in `FormField<DateTime>` so missing joining dates show an inline validation error (`Please select a joining date`).
3. **Reports Pagination Note (`lib/screens/reports_screen.dart`)**:
   - Added a subtle `"Showing loaded page employees"` caption under `Department Breakdown` whenever `store.hasMorePages` is `true`.

---

## 3. Modified Dart Files
- `lib/models/employee.dart`
- `lib/state/employee_store.dart`
- `lib/screens/add_employee_screen.dart`
- `lib/screens/reports_screen.dart`
- `test/employee_test.dart`

*(No UI layouts, colors, themes, or navigation structures were redesigned.)*

---

## 4. Testing Results
- **`flutter analyze`**: **0 errors** (15 info notices for `package:flutter/material.dart` deprecation in Flutter 3.50.4).
- **`flutter test`**: **8 / 8 tests passed** (`00:02 +8: All tests passed!`):
  - `test/employee_test.dart` (4 tests): Laravel JSON mapping, offline calendar-year boundary (`>5`, `==5`, `<5`, `Inactive`), `EmployeeStore` API CRUD + filters, Laravel `422` validation parsing.
  - `test/frontend_functional_test.dart` (4 widget tests): Login validation & Auto-Fill, Dashboard + Directory + Search + Filters + Green Rule + Reports + Profile/Logout, Details + Delete confirmation, Add Employee form validation.
- **Android Device (`I2305`)**: Not currently connected via USB (`No supported devices found with name or id matching '10BEA511UQ0015J'`), so live device re-deployment was skipped; reconnect USB and run `flutter run -d 10BEA511UQ0015J`.

---

## 5. Remaining Issues
- **Live Laravel + MySQL Backend**: PHP, Composer, and MySQL are not installed on this Windows machine, so live MySQL persistence has not been tested against a running Laravel server yet.
- **Local Auth**: `LoginScreen` uses local demo credentials (`admin@zylu.com` / `zylu@2026`) until connected to a Laravel auth endpoint.
