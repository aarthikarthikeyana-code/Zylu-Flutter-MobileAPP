# Zylu Employee Management — Frontend Functional Test Report (`ZYLU_FRONTEND_TEST_REPORT.md`)

## Test Summary
- **Total Test Cases**: 22
- **Passed**: 17 (verified via automated `flutter test` with `MockClient` + static/widget checks)
- **Failed**: 1 (observed on physical Android device when Laravel server is offline)
- **Not Tested**: 4 (require live Laravel/MySQL server or manual physical-device interaction)
- **Android Device Testing Status**: App built & installed on `I2305` (`10BEA511UQ0015J`). Offline timeout banner observed on device screenshot; live MySQL CRUD and physical-device Google Maps tap are **NOT TESTED** in automated runs.

---

## Detailed Test Cases

| ID | Screen / Module | Test Scenario | Expected Result | Actual Result | Status | Bug / Source File / Recommendation |
|----|----------------|---------------|-----------------|---------------|--------|------------------------------------|
| TC-01 | Login | Enter invalid admin credentials & tap Sign In | Show error message, remain on Login | Showed `'Invalid admin email or password.'` | **PASS** | — |
| TC-02 | Login | Tap Auto-Fill (`admin@zylu.com` / `zylu@2026`) & Sign In | Navigate to `MainShell` / `DashboardScreen` | Navigated cleanly (`onLoginSuccess` called) | **PASS** | Hardcoded credentials in `lib/screens/login_screen.dart` |
| TC-03 | Dashboard | Display statistics (`Total`, `Active`, `Inactive`, `5+ Years & Active`) | Counts match API `/api/dashboard` (`4`, `3`, `1`, `1`) | Rendered exact counts from `EmployeeStore` | **PASS** | — |
| TC-04 | Dashboard | Run on Android (`I2305`) without local Laravel server | Display fallback data or clear empty state | Showed `0` counts + timeout banner (`http://192.168.1.7:8000/api`) | **FAIL** | **BUG-01**: `lib/state/employee_store.dart` has no offline cache/fallback when backend is down |
| TC-05 | Dashboard | Tap `Zylu HQ` location pill on Android | Open Google Maps app or browser to Zylu HQ | Pill is wired to `url_launcher`, not tapped live | **NOT TESTED** | Verify manually on `I2305` (`lib/screens/dashboard_screen.dart`) |
| TC-06 | Directory | List all employees (Active + Inactive) | All 4 employees displayed with correct info | All employees rendered cleanly | **PASS** | — |
| TC-07 | Directory | Search by employee code (`EMP004`) | Filter list to `Suresh Babu` | Filtered to `Suresh Babu` | **PASS** | — |
| TC-08 | Directory | Filter by `Inactive` chip | Show only `Vikram Singh` | Showed `Vikram Singh`, no green badge | **PASS** | — |
| TC-09 | Directory | Filter by `Eligible` chip | Show only Active > 5 yrs employees | Verified in `EmployeeStore` API query (`eligible=true`) | **PASS** | — |
| TC-10 | Green Rule | Active > 5 yrs (`EMP001`, 6 yrs) | Highlighted GREEN (`#16A34A`) + `5+ Years • Active` | Green badge & banner rendered | **PASS** | — |
| TC-11 | Green Rule | Active == 5 yrs (`EMP004`, 5 yrs) | NOT highlighted green | No green badge rendered | **PASS** | — |
| TC-12 | Green Rule | Active < 5 yrs (`EMP005`, 2 yrs) | NOT highlighted green | No green badge rendered | **PASS** | — |
| TC-13 | Green Rule | Inactive > 5 yrs (`EMP008`, 8 yrs) | NOT highlighted green | No green badge rendered | **PASS** | — |
| TC-14 | Details | View employee info (`Aarthi Karthikeyan`) | Display email, phone, designation, dept, date, `6 Years` | All fields rendered accurately | **PASS** | — |
| TC-15 | Add | Submit empty form | Show mandatory field validation errors | Showed name, email, phone validation errors | **PASS** | **BUG-02**: `Joining Date` validates via SnackBar instead of inline `FormField` (`lib/screens/add_employee_screen.dart`) |
| TC-16 | Add | Create valid employee via `POST /api/employees` | Employee added & dashboard count increments | Verified in `EmployeeStore` `MockClient` test (`2 -> 3`) | **PASS** | — |
| TC-17 | Edit | Update existing employee via `PUT /api/employees/{id}` | Updated fields reflected in store/UI | Verified in `EmployeeStore` `MockClient` test | **PASS** | — |
| TC-18 | Delete | Tap Delete → Cancel in confirmation dialog | Dialog closes, employee preserved | Employee count remained `4` | **PASS** | — |
| TC-19 | Delete | Tap Delete → Confirm Delete | Employee removed, count decrements (`4 -> 3`) | Employee removed, `totalCount` became `3` | **PASS** | — |
| TC-20 | Reports | View Workforce Reports tab | Display active rate & eligible count (`1 Eligible Employees`) | Rendered `Workforce Reports` & `1 Eligible Employees` | **PASS** | **BUG-03**: `deptCounts` only sums loaded page if paginated (`lib/screens/reports_screen.dart`) |
| TC-21 | Profile | View Profile & tap Logout | Display `Zylu HR Admin` & trigger `onLogout` | Rendered & triggered `onLogout` | **PASS** | — |
| TC-22 | Live E2E | Full CRUD persistence against MySQL + Laravel on `I2305` | Data persists across app restart | Laravel/MySQL not installed on this PC | **NOT TESTED** | Install PHP 8.2+, Composer, MySQL 8.0+ |

---

## Identified Bugs & Priority Corrections

1. **BUG-01 (High — Offline/Standalone Resilience)**:
   - **File**: `lib/state/employee_store.dart`
   - **Issue**: When the Laravel server is unreachable (as seen in the `I2305` screenshot), `DashboardScreen` displays `0` counts and `"No employees added yet."`.
   - **Recommendation**: Cache the last successful API response locally (e.g. `shared_preferences` or `sqflite`) or show a clear offline-mode notice with cached data.
2. **BUG-02 (Medium — Form Validation UX)**:
   - **File**: `lib/screens/add_employee_screen.dart`
   - **Issue**: `Joining Date` is validated with a `SnackBar` inside `_save()` instead of an inline `FormField` error, and `Location` only offers 4 preset dropdown values.
   - **Recommendation**: Wrap `Joining Date` in `FormField<DateTime>` for inline validation.
3. **BUG-03 (Low — Reports Pagination Accuracy)**:
   - **File**: `lib/screens/reports_screen.dart`
   - **Issue**: `deptCounts` iterates over `store.allEmployees` (currently loaded page), which would undercount departments if > 15 employees exist across multiple pages.
   - **Recommendation**: Return `departments` breakdown from `GET /api/dashboard`.
