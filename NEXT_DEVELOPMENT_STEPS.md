# Next Development Steps (`NEXT_DEVELOPMENT_STEPS.md`)

> **Status**: Audit & documentation complete. Awaiting user approval before modifying application code or running backend setup.

## Step 1: Prepare Local PHP, Composer & MySQL Environment
1. Install **PHP 8.2+**, **Composer**, and **MySQL 8.0+** (or install **XAMPP / Laragon** for Windows).
2. Create a MySQL database named `zylu_employees`.

## Step 2: Initialize & Test the Laravel Backend (`backend/`)
1. Copy `.env.example` to `.env` inside `backend/` and configure MySQL credentials:
   ```env
   DB_CONNECTION=mysql
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_DATABASE=zylu_employees
   DB_USERNAME=root
   DB_PASSWORD=
   ```
2. Install Composer dependencies, run migrations & seeders, and run feature tests:
   ```powershell
   cd backend
   composer install
   php artisan key:generate
   php artisan migrate --seed
   php artisan test
   ```
3. Start the Laravel development server accessible on LAN:
   ```powershell
   php artisan serve --host=0.0.0.0 --port=8000
   ```

## Step 3: Complete Flutter Async UX Enhancements
1. Add `RefreshIndicator` (pull-to-refresh) to `DashboardScreen` and `EmployeeDirectoryScreen`.
2. Show a non-intrusive loading bar when `store.isLoading` is `true` and display an error `SnackBar` if a remote create/update/delete fails.
3. Add a unit test for `EmployeeStore.syncFromApi()` using `http/testing.dart` (`MockClient`).

## Step 4: End-to-End Verification on Android Device
1. Run `flutter analyze` and `flutter test`.
2. Launch on Android phone (`I2305`) against the live Laravel + MySQL server:
   ```powershell
   flutter run -d 10BEA511UQ0015J --dart-define=API_BASE_URL=http://192.168.1.7:8000/api/v1
   ```
3. Verify:
   - All employees load from MySQL.
   - Add, Edit, Toggle Status, and Delete persist in MySQL across app restarts.
   - Green highlight (`#16A34A`) appears **only** for `is_active == true` AND `> 5` completed calendar years (and never for `== 5` years or `is_active == false`).
