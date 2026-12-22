# Flutter ↔ Laravel API Integration (`FLUTTER_API_INTEGRATION.md`)

## 1. Centralized API Configuration
- File: `lib/core/config/api_config.dart`
- `ApiConfig.baseUrl` defaults to `http://192.168.1.7:8000/api` (PC LAN IP for physical Android device; never `localhost`).
- Supports `--dart-define=API_BASE_URL=...` for emulator (`http://10.0.2.2:8000/api`) or custom server hosts.
- `android/app/src/main/AndroidManifest.xml` has `android.permission.INTERNET` and `android:usesCleartextTraffic="true"`.

## 2. Model & Eligibility Source of Truth
- File: `lib/models/employee.dart`
- `Employee.fromJson` maps Laravel fields: `id` (`dbId`), `employee_code` (`id`), `full_name` (`name`), `email`, `phone`, `designation`, `department`, `joining_date`, `employment_status` (`isActive`), `profile_image`, `experience_years`, `experience_display`, and `is_eligible_for_green_highlight`.
- `Employee.isEligibleForGreenHighlight()` returns the backend-supplied `is_eligible_for_green_highlight` directly—Flutter does not independently calculate tenure eligibility.
- Hardcoded `_seedEmployees` was removed from `EmployeeStore`.

## 3. REST Client & State Management
- `lib/services/employee_api_service.dart`:
  - `GET /api/dashboard`
  - `GET /api/employees` (`search`, `status`, `eligible`, `page`, `per_page`)
  - `GET /api/employees/{id}`
  - `POST /api/employees`
  - `PUT /api/employees/{id}`
  - `DELETE /api/employees/{id}`
  - Handles `SocketException`, `TimeoutException`, `FormatException`, and Laravel `422` field validation errors via `ApiException`.
- `lib/state/employee_store.dart`:
  - Manages loading (`isLoading`, `isLoadingMore`), pagination (`hasMorePages`), `errorMessage`, dashboard stats, and reactive CRUD refreshes.
