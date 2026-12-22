# Zylu Employee Management — Production Blocker Fix Report (`ZYLU_PRODUCTION_BLOCKER_FIX_REPORT.md`)

## 1. Blockers Resolved
1. **Android Package ID & App Label** (`android/app/build.gradle.kts`, `android/app/src/main/kotlin/com/zylu/employee_management/MainActivity.kt`, `android/app/src/main/AndroidManifest.xml`):
   - Replaced `com.example.zylu_employee_management` with `com.zylu.employee_management` and updated `android:label` to `Zylu Employee Management`.
2. **Release Signing & Secret Exclusion** (`android/app/build.gradle.kts`, `.gitignore`):
   - Configured `release` build type to load `android/key.properties` when present (without generating or committing any `.jks` or passwords) and added `/android/key.properties`, `*.jks`, `*.keystore`, and `/backend/.env` to `.gitignore`.
3. **Production HTTPS Enforcement & Cleartext Protection** (`lib/core/config/api_config.dart`, `android/app/build.gradle.kts`, `AndroidManifest.xml`):
   - `ApiConfig.baseUrl` now defaults to `https://api.zylu.com/api` in `kReleaseMode` (and `http://192.168.1.7:8000/api` in debug, or `--dart-define=API_BASE_URL=...`).
   - `AndroidManifest.xml` uses `android:usesCleartextTraffic="${usesCleartextTraffic}"` (`false` in `release`, `true` in `debug`).
4. **Disabled Offline Demo Auth in Release Builds** (`lib/core/config/api_config.dart`, `lib/screens/login_screen.dart`, `lib/state/employee_store.dart`):
   - Added `ApiConfig.allowOfflineDemoAuth = !kReleaseMode` so the Auto-Fill demo card and offline credential fallback are excluded from release builds.
5. **Laravel API Performance & Rate Limiting** (`backend/routes/api.php`, `backend/config/cors.php`, `backend/app/Http/Controllers/Api/EmployeeController.php`, `backend/app/Http/Controllers/Api/ReportController.php`):
   - Added `throttle:5,1` on `POST /api/login` and `throttle:60,1` on authenticated API routes.
   - Updated `cors.php` to read `CORS_ALLOWED_ORIGINS` from environment variables.
   - Replaced `Employee::all()` in `dashboard()` and `ReportController::index()` with SQL `count()` / `whereDate` / `withCount` queries.

## 2. Actual Test & Build Results
- **`flutter analyze`**: **0 errors** (15 `material.dart` deprecation info notices).
- **`flutter test`**: **8 / 8 tests passed** (`00:02 +8: All tests passed!`).
- **`flutter build apk --release`**: **Succeeded** (`build\app\outputs\flutter-apk\app-release.apk`, `49.9MB`).
- **Laravel PHPUnit & MySQL**: **Not executed** (PHP, Composer, and MySQL are not installed on this machine).
