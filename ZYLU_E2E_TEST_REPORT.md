# Zylu Employee Management — End-to-End Test Report (`ZYLU_E2E_TEST_REPORT.md`)

## 1. Environment Availability
- **Flutter SDK**: `3.50.4` / Dart `3.14.4` (Available)
- **Android Device**: `I2305` (`10BEA511UQ0015J`, Android 16 / API 36) (Connected)
- **PHP / Composer / MySQL**: **NOT INSTALLED** on this Windows machine (`php`, `composer`, `mysql` not found). Live Laravel + MySQL E2E execution is **NOT TESTED**.

## 2. Test Case Matrix (Summary: 24 Total | 11 PASS (Mocked/Offline) | 0 FAIL | 13 NOT TESTED (Live Backend/Manual))

| ID | Scenario | Expected Result | Actual Result | Status | Source File |
|----|----------|-----------------|---------------|--------|-------------|
| E2E-01 | Flutter app launch & Splash transition | Splash renders & transitions cleanly | Verified in `flutter test` & prior `I2305` launch | **PASS** | `lib/screens/splash_screen.dart` |
| E2E-02 | Laravel backend startup & MySQL connection | `php artisan serve` + MySQL connected | PHP/Composer/MySQL not installed | **NOT TESTED** | `backend/bootstrap/app.php` |
| E2E-03 | Admin Login validation & Auto-Fill | Invalid rejected; valid navigates to Dashboard | Verified in `frontend_functional_test.dart` | **PASS** | `lib/screens/login_screen.dart` |
| E2E-04 | Dashboard stats (`Total`, `Active`, `Inactive`, `Eligible`) | Matches `/api/dashboard` (`4`, `3`, `1`, `1`) | Verified with `MockClient` in `flutter test` | **PASS** | `lib/screens/dashboard_screen.dart` |
| E2E-05 | Create employee (`POST /api/employees`) + validation | Form validates empty fields; valid POST updates store | Verified in `employee_test.dart` & `frontend_functional_test.dart` | **PASS** | `lib/screens/add_employee_screen.dart` |
| E2E-06 | Read Directory & Employee Details | Lists all employees; opens full profile | Verified in `frontend_functional_test.dart` | **PASS** | `lib/screens/employee_directory_screen.dart`, `employee_details_screen.dart` |
| E2E-07 | Update employee (`PUT /api/employees/{id}`) | Updated fields reflected across store | Verified with `MockClient` in `employee_test.dart` | **PASS** | `lib/state/employee_store.dart` |
| E2E-08 | Delete employee confirmation & `DELETE` | Cancel preserves; Confirm deletes & updates counts | Verified in `frontend_functional_test.dart` | **PASS** | `lib/screens/employee_details_screen.dart` |
| E2E-09 | Search (`EMP004`) & Filters (`Active`, `Inactive`, `Eligible`) | Returns matching subset | Verified in `frontend_functional_test.dart` | **PASS** | `lib/screens/employee_directory_screen.dart` |
| E2E-10 | Green eligibility (`>5`, `==5`, `<5`, `Inactive`) | Only Active `>5` completed calendar years is GREEN | Verified in `employee_test.dart` | **PASS** | `lib/models/employee.dart` |
| E2E-11 | Reports & Profile / Logout | Displays active rate, eligible count, and logs out | Verified in `frontend_functional_test.dart` | **PASS** | `lib/screens/reports_screen.dart`, `profile_screen.dart` |
| E2E-12 | Live MySQL persistence across app restarts | Add/Edit/Delete persist in MySQL after restart | Requires live MySQL + Laravel server | **NOT TESTED** | `backend/app/Http/Controllers/Api/EmployeeController.php` |
| E2E-13 | Live `Zylu HQ` Google Maps tap on `I2305` | Opens Google Maps app/browser | Requires manual tap on physical device | **NOT TESTED** | `lib/screens/dashboard_screen.dart` |
| E2E-14 | Live Laravel PHPUnit feature tests (`11` scenarios) | All Laravel API & DB tests pass | Requires PHP & Composer | **NOT TESTED** | `backend/tests/Feature/EmployeeApiTest.php` |
