# Zylu Employee Management — Frontend Audit (`FRONTEND_AUDIT.md`)

## 1. Current Project Structure & Dependencies
- **Flutter SDK**: `>=3.2.0 <4.0.0` (verified on Flutter `3.50.4` / Dart `3.14.4`)
- **Dependencies** (`pubspec.yaml`):
  - `flutter` (SDK)
  - `cupertino_icons: ^1.0.8`
  - `http: ^1.2.2`
  - `url_launcher: ^6.3.1`
- **Dev Dependencies**: `flutter_test` (SDK), `flutter_lints: ^4.0.0`
- **Assets**: `assets/images/splash_character.jpg`, `assets/images/dashboard_building.jpg`, `assets/images/add_employee_3d.jpg`
- **Total Dart Files**: 18 (`17` in `lib/`, `1` in `test/`)

---

## 2. Screen & Feature Classification

| Feature / Screen | File | Status | Notes |
|------------------|------|--------|-------|
| Splash Screen | `lib/screens/splash_screen.dart` | **Completed & Working** | Branded Zylu intro, 3D illustration, animated loader, overflow-safe `LayoutBuilder`. |
| Admin Login Screen | `lib/screens/login_screen.dart` | **Completed (Local Auth)** | Uses hardcoded demo credentials (`admin@zylu.com` / `zylu@2026`) with Auto-Fill card; not yet wired to Laravel Sanctum/API auth. |
| Dashboard | `lib/screens/dashboard_screen.dart` | **Completed & Working** | `Admin ⌄` menu, notifications sheet, clickable `Zylu HQ` Google Maps link (`url_launcher`), 2×2 live stats grid, `Recent Employees`, `RefreshIndicator`, error banner. |
| Employee Directory | `lib/screens/employee_directory_screen.dart` | **Completed & Working** | Debounced search (`full_name`, `employee_code`), `All`/`Active`/`Inactive`/`Eligible` chips, pagination (`Load More`), loading/empty/error states. |
| Employee Details | `lib/screens/employee_details_screen.dart` | **Completed & Working** | Profile header, personal & employment details, `experienceDisplay`, green eligibility banner, `Edit`, `Delete`, and `⋮` status toggle. |
| Add / Edit Employee | `lib/screens/add_employee_screen.dart` | **Completed & Working** | Validated form (`employee_code`, `full_name`, `email`, `phone`, `designation`, `department`, `location`, `joining_date`, `Active`/`Inactive`), Laravel `422` error display. |
| Reports | `lib/screens/reports_screen.dart` | **Completed & Working** | Active workforce rate, eligible employee card, department breakdown. |
| Profile | `lib/screens/profile_screen.dart` | **Completed (Static Info)** | Static HR Admin info (`Zylu HR Admin`, `admin@zylu.com`) + functional `Logout` button. |
| Bottom Navigation | `lib/widgets/zylu_bottom_nav.dart` | **Completed & Working** | 4 tabs (`Home`, `Employees`, `Reports`, `Profile`) + center `+` Add button. |

---

## 3. Green Eligibility Business Rule Verification
- **Frontend (`lib/models/employee.dart`)**:
  - `Employee.fromJson` reads `is_eligible_for_green_highlight` and `experience_display` directly from the Laravel API response (`isEligibleForGreenHighlight() => isEligibleGreen`). Flutter does **not** use a 365-day approximation or override backend eligibility.
- **Backend (`backend/app/Services/EmployeeEligibilityService.php`)**:
  - `calculateExperienceYears()` uses Carbon's `joining_date->startOfDay()->diffInYears($now->startOfDay())` (exact completed calendar years, accounting for leap years and exact anniversaries).
  - `isEligibleForGreenHighlight()` returns `true` **only** when `employment_status === 'Active'` and `calculateExperienceYears() > 5` (so `== 5` completed years returns `false`, and `Inactive` is never eligible).

---

## 4. Hardcoded Data & Remaining Issues
1. **Hardcoded Admin Credentials** (`lib/screens/login_screen.dart`): `demoEmail = 'admin@zylu.com'`, `demoPassword = 'zylu@2026'` (not authenticated against Laravel).
2. **Hardcoded Profile & Dashboard Labels** (`lib/screens/profile_screen.dart`, `lib/screens/dashboard_screen.dart`): Static `'Zylu HR Admin'`, `'admin@zylu.com'`, `'3'` notification badge count, `'Admin Session Active'` tile.
3. **Preset Dropdown Lists** (`lib/screens/add_employee_screen.dart`): `_designations`, `_departments`, `_locations` are preset client-side (safely extended if an existing record has a custom value).
4. **Live Backend & MySQL Not Executed Locally**: PHP, Composer, and MySQL are not installed on this Windows PC, so live end-to-end API + MySQL persistence has not been verified on the device yet.
5. **Client-Side Code Suggestion**: `EmployeeStore.generateNextId()` suggests `EMPxxx` client-side based on loaded employees (server still validates uniqueness on `POST /api/employees`).

---

## 5. Laravel Backend Readiness
- **Ready on Flutter Side**: `ApiConfig` (`lib/core/config/api_config.dart`), `EmployeeApiService` (`lib/services/employee_api_service.dart`), `EmployeeStore` (`lib/state/employee_store.dart`), `Employee.fromJson`/`toJson`, `AndroidManifest.xml` (`INTERNET` + `usesCleartextTraffic="true"`).
- **Automated Verification**: `flutter test` (`test/employee_test.dart`) passes **3 / 3** `MockClient` tests covering `is_eligible_for_green_highlight`, dashboard + directory + CRUD endpoints, and `422` validation error parsing.
