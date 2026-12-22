# Zylu Employee Management — Regression Test Report (`ZYLU_REGRESSION_TEST_REPORT.md`)

## 1. Automated Flutter Regression Results (`flutter analyze` & `flutter test`)
- **`flutter analyze`**: **0 errors** (15 `material.dart` deprecation info notices in Flutter `3.50.4`).
- **`flutter test`**: **8 / 8 tests passed** (`00:02 +8: All tests passed!`):
  1. `Uses backend is_eligible_for_green_highlight without local recalc` — **PASS**
  2. `Offline calendar-year calculation handles >5, ==5, <5, and Inactive` (including leap-year `2020-02-29` boundary) — **PASS**
  3. `Loads dashboard, employees, search, filter, and CRUD via API` (`MockClient`) — **PASS**
  4. `Parses Laravel 422 validation errors into ApiException` — **PASS**
  5. `Login Screen validates credentials and signs in via Auto-Fill` — **PASS**
  6. `Dashboard, Directory, Search, Filters, Green Rule, Reports & Profile` — **PASS**
  7. `Employee Details, Edit, Add validation, and Delete confirmation` — **PASS**
  8. `Add Employee form validates empty & invalid fields` — **PASS**

## 2. Backend & Live MySQL Regression Status
- **Laravel PHPUnit & MySQL Persistence**: **NOT TESTED** — PHP, Composer, and MySQL are not installed on this Windows machine.
- **Android Physical Device (`I2305`)**: Earlier APK build/launch succeeded; live manual smoke test of `Zylu HQ` → Google Maps and live MySQL persistence remain **NOT TESTED**.
