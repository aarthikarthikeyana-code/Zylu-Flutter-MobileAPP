# Zylu Employee Management — Remaining Issues & Risks (`ZYLU_REMAINING_ISSUES.md`)

1. **Critical / Environment Blocker — Live Laravel & MySQL Execution**:
   - PHP 8.2+, Composer, and MySQL 8.0+ are not installed on this PC, so `composer install`, `php artisan migrate --seed`, `php artisan test`, and live MySQL persistence have not been executed yet.
2. **Medium — Local Offline Auth Fallback (`lib/screens/login_screen.dart`, `lib/state/employee_store.dart`)**:
   - When the Laravel server is unreachable, `EmployeeStore.login()` falls back to local demo credentials. This should be disabled for production builds once Laravel Sanctum is deployed.
3. **Low — `EmployeeController` vs `EmployeeRepositoryInterface`**:
   - `EmployeeRepositoryInterface` and `EloquentEmployeeRepository` exist in `backend/app/Repositories/`, while `EmployeeController` currently uses Eloquent directly; binding the repository in `AppServiceProvider` is optional cleanup for later.
4. **Low — Manual Device Verification**:
   - Live tap on `Zylu HQ` → Google Maps on `I2305` needs a quick manual check on the physical phone.
