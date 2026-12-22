# Zylu Employee Management — Security Fix Report (`ZYLU_SECURITY_FIX_REPORT.md`)

## Security Fixes Applied

| ID | Vulnerability / Risk | Fix Applied | File(s) |
|----|----------------------|-------------|---------|
| SEC-01 | Cleartext HTTP allowed in Android release | `usesCleartextTraffic` set to `false` in `release` build type via `manifestPlaceholders` | `android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml` |
| SEC-02 | Hardcoded demo credentials & offline login fallback in release | Gated behind `ApiConfig.allowOfflineDemoAuth = !kReleaseMode` | `lib/core/config/api_config.dart`, `lib/screens/login_screen.dart`, `lib/state/employee_store.dart` |
| SEC-03 | Unthrottled login & API endpoints | Added `throttle:5,1` on `/api/login` and `throttle:60,1` on `auth:sanctum` routes | `backend/routes/api.php` |
| SEC-04 | Wildcard CORS `allowed_origins => ['*']` | Replaced with `env('CORS_ALLOWED_ORIGINS', 'http://localhost')` | `backend/config/cors.php` |
| SEC-05 | Potential secret commits (`.jks`, `key.properties`, `backend/.env`) | Added explicit ignore rules | `.gitignore` |

## Remaining Security Items
- Provide a production `.jks` keystore and `android/key.properties` before Play Store / enterprise release (currently falls back to debug signing when `key.properties` is absent).
- Set `APP_ENV=production` and `APP_DEBUG=false` in the live server `backend/.env`.
