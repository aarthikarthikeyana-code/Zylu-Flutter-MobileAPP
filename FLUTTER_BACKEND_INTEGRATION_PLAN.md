# Flutter ↔ Laravel Backend Integration Plan (`FLUTTER_BACKEND_INTEGRATION_PLAN.md`)

> **Constraint**: Preserve all approved Zylu UI screens, colors, layouts, and navigation.

---

## 1. Existing Flutter Integration Foundation (Already Built)
- `lib/core/config/api_config.dart`: Centralized `ApiConfig.baseUrl` (`http://192.168.1.7:8000/api` for physical Android device, `--dart-define=API_BASE_URL=...` override for emulator `http://10.0.2.2:8000/api`).
- `lib/services/employee_api_service.dart`: Implements `fetchDashboard`, `fetchEmployees`, `fetchEmployee`, `createEmployee`, `updateEmployee`, `deleteEmployee`, and `ApiException` (`422` field error parsing, timeout, and socket error handling).
- `lib/models/employee.dart`: Maps Laravel JSON (`employee_code`, `full_name`, `employment_status`, `experience_years`, `experience_display`, `is_eligible_for_green_highlight`).
- `lib/state/employee_store.dart`: Manages loading states, pagination, search/filters, and CRUD refreshes.

---

## 2. Planned Enhancements Once Backend Is Approved & Running
1. **Authentication Token Handling**:
   - Add `login(email, password)`, `logout()`, and `fetchProfile()` to `EmployeeApiService`.
   - Store the Sanctum Bearer token in `flutter_secure_storage` (or in-memory session) and attach `Authorization: Bearer <token>` to all `/api/*` requests.
   - Update `LoginScreen` (`lib/screens/login_screen.dart`) to call `POST /api/login` instead of checking hardcoded `demoEmail`/`demoPassword` locally.
2. **Reports Endpoint Integration**:
   - Add `fetchReports()` (`GET /api/reports`) so `ReportsScreen` (`lib/screens/reports_screen.dart`) displays full-dataset department counts from MySQL rather than only the currently loaded page (`BUG-03`).
3. **Profile Endpoint Integration**:
   - Populate `ProfileScreen` (`lib/screens/profile_screen.dart`) from `GET /api/profile` and call `POST /api/logout` on Logout.
4. **Offline / Sync Clarity**:
   - Keep `EmployeeStore`'s graceful fallback or add a clear `"Offline Demo Mode"` chip when the Laravel server is unreachable so HR always knows whether data is live from MySQL or local fallback.

---

## 3. Recommended Development Sequence (After Approval)
1. **Install & Configure Environment**: PHP 8.2+, Composer, MySQL 8.0+, create `zylu_employee_management` database.
2. **Finalize Laravel Schema & Auth**: Add `users`, `departments`, `designations` migrations + `AuthController` + `ReportController`, run `php artisan migrate --seed` and `php artisan test`.
3. **Wire Auth, Reports & Profile in Flutter**: Connect `LoginScreen`, `ReportsScreen`, and `ProfileScreen` to Laravel endpoints.
4. **End-to-End Android Verification**: Run `php artisan serve --host=0.0.0.0 --port=8000` and `flutter run -d 10BEA511UQ0015J --dart-define=API_BASE_URL=http://192.168.1.7:8000/api` and verify all CRUD + green eligibility rules against MySQL.
