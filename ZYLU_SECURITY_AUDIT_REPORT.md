# Zylu Employee Management — Security Audit Report (`ZYLU_SECURITY_AUDIT_REPORT.md`)

## Security Findings Matrix

| ID | Area | Finding | Classification | Remediation |
|----|------|---------|----------------|-------------|
| SEC-01 | Android Cleartext HTTP | `android:usesCleartextTraffic="true"` in `android/app/src/main/AndroidManifest.xml` allows unencrypted HTTP. | **Requires Correction** | Remove `usesCleartextTraffic="true"` and enforce HTTPS in production. |
| SEC-02 | Hardcoded Demo Credentials & Offline Fallback | `lib/screens/login_screen.dart` & `lib/state/employee_store.dart` embed demo admin credentials and an Auto-Fill button. | **Requires Correction** | Remove Auto-Fill card and offline credential fallback for production builds. |
| SEC-03 | API Rate Limiting | `/api/login` and `/api/*` in `backend/routes/api.php` lack rate limiting (`throttle`). | **Not Implemented** | Add `throttle:5,1` on `/api/login` and `throttle:60,1` on authenticated API routes. |
| SEC-04 | CORS Wildcard | `backend/config/cors.php` sets `'allowed_origins' => ['*']`. | **Requires Correction** | Restrict `allowed_origins` to approved domains/clients in production. |
| SEC-05 | Debug Mode | `backend/.env.example` sets `APP_DEBUG=true`. | **Requires Correction** | Enforce `APP_DEBUG=false` and `APP_ENV=production` on live server. |
| SEC-06 | Password Hashing & SQL Injection | Passwords use `Hash::make` (`User` `'hashed'` cast); queries use Eloquent parameterized bindings. | **Ready** | — |
| SEC-07 | Token Persistence | Sanctum token stored in memory only (`EmployeeApiService`). | **Not Implemented** | Use `flutter_secure_storage` if session persistence across restarts is desired. |
| SEC-08 | Live Sanctum Auth Tests | `EmployeeApiTest` written but not executed (PHP/MySQL unavailable). | **Not Tested** | Execute `php artisan test` on target PHP 8.2+ environment. |
