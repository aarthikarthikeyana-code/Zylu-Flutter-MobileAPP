# Zylu Employee Management Application (Flutter + PHP Laravel + MySQL)

A full-stack Employee Management mobile application built with **Flutter** (frontend) and **PHP Laravel + MySQL** (backend), following a specification-driven development workflow.

## Core Business Rule
- Displays **all employees** (Active and Inactive).
- Highlights an employee in **Green (`#16A34A`)** **only when**:
  1. Employment status is **Active**.
  2. **More than 5 completed calendar years** have passed since `joining_date` (exact calendar-year/month/day calculation; `== 5` years and `Inactive` employees do **not** qualify).

---

## Project Structure
- `lib/` — Flutter mobile app (Splash, Admin Login, Dashboard, Employee Directory, Employee Details, Add/Edit Employee, Reports, Profile, and `Zylu HQ` → Google Maps).
- `backend/` — PHP Laravel 11 REST API + MySQL schema (`users`, `departments`, `designations`, `employees`), Sanctum auth, `EmployeeEligibilityService`, seeders, and PHPUnit tests.
- `test/` — Flutter unit & widget tests (`8 / 8` passing).
- `SPEC.md` — System specification ([SPEC.md](SPEC.md)).
- `ARCHITECTURE.md` — System architecture ([ARCHITECTURE.md](ARCHITECTURE.md)).
- `FINAL_RUN_INSTRUCTIONS.md` — Step-by-step run guide ([FINAL_RUN_INSTRUCTIONS.md](FINAL_RUN_INSTRUCTIONS.md)).

---

## Quick Start

### 1. Run PHP Laravel + MySQL Backend (`backend/`)
Requires **PHP 8.2+**, **Composer**, and **MySQL 8.0+**:
```powershell
cd backend
composer install
copy .env.example .env
php artisan key:generate
# Configure DB_DATABASE=zylu_employee_management in .env
php artisan migrate --seed
php artisan test
php artisan serve --host=0.0.0.0 --port=8000
```

### 2. Run Flutter Mobile App
```powershell
flutter pub get
flutter test
# Connected to Laravel API (replace IP with your PC LAN IP):
flutter run --dart-define=API_BASE_URL=http://<YOUR_PC_LAN_IP>:8000/api
```
*(Or run `flutter build apk --release` for a standalone HR demo APK with in-memory fallback data.)*

### Demo Admin Login
- **Email**: `admin@zylu.com`
- **Password**: `zylu@2026`
