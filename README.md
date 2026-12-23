# Zylu Employee Management Application

A full-stack **Employee Management** mobile application built with **Flutter** (Android/cross-platform frontend) and **PHP Laravel 11 + MySQL** (REST API backend), developed with a specification-driven architecture and Zylu's corporate brand identity.

---

## Core Business Rule (Tenure Eligibility)
- Displays **all employees** (Active and Inactive).
- Highlights an employee in **Green (`#16A34A`)** **exclusively when**:
  1. Employment status is **Active**, **AND**
  2. **More than 5 completed calendar years** have passed since `joining_date` (exact calendar-year/month/day comparison; `== 5` completed years and `Inactive` employees do **not** qualify).
- Eligibility is computed centrally in Laravel (`EmployeeEligibilityService`) and mirrored in Flutter's offline demo fallback.

---

## Features
- **Cinematic 3D Motion-Graphics Splash Screen**: 5.8s native Flutter `CustomPainter` + `Matrix4` brand intro.
- **Admin Authentication**: Manual sign-in backed by Laravel Sanctum token auth (with offline demo fallback).
- **3D-Inspired Dashboard**: Animated KPI counters (Total, Active, Inactive, 5+ Years & Active), clickable **Zylu HQ** Google Maps location card, and Recent Employees.
- **Employee Directory**: Search by name or employee code, filter by `All` / `Active` / `Inactive` / `Eligible`, and green `#16A34A` tenure highlighting.
- **Employee Details & CRUD**: Full profile view, Add & Edit forms with international E.164 country-code phone validation (`+91` India default), and Delete confirmation dialog.
- **Workforce Reports & Profile**: Animated radial progress rings (`ZyluProgressRing`), department breakdown bars, and Admin Profile with Logout confirmation.
- **Android Back-Button Tab History**: Hardware/system back button navigates cleanly through visited tabs.

---

## Technologies Used
| Layer | Stack |
|---|---|
| **Mobile Frontend** | Flutter (Dart 3), Material 3, Native Animations & `CustomPainter`, `http`, `url_launcher` |
| **Backend API** | PHP 8.2+, Laravel 11, Laravel Sanctum, Carbon Date Handling |
| **Database** | MySQL 8.0 (`users`, `departments`, `designations`, `employees`) |
| **Testing** | `flutter_test` (13 unit & widget tests), PHPUnit (Laravel feature/unit tests) |

---

## Architecture & Key Documents
- `lib/` — Flutter UI screens, 3D design system (`zylu_3d_widgets.dart`), state (`EmployeeStore`), and REST client (`EmployeeApiService`).
- `backend/` — Laravel 11 API controllers, `EmployeeEligibilityService`, form requests, API resources, migrations, seeders, and PHPUnit tests.
- [SPEC.md](SPEC.md) — Functional & business-rule specification.
- [ARCHITECTURE.md](ARCHITECTURE.md) — End-to-end Flutter + Laravel system architecture.
- [LARAVEL_BACKEND_ARCHITECTURE.md](LARAVEL_BACKEND_ARCHITECTURE.md) — Backend service & controller design.
- [MYSQL_DATABASE_DESIGN.md](MYSQL_DATABASE_DESIGN.md) — Relational MySQL schema & indexes.
- [REST_API_SPECIFICATION.md](REST_API_SPECIFICATION.md) — Endpoint contracts & validation rules.
- [FINAL_RUN_INSTRUCTIONS.md](FINAL_RUN_INSTRUCTIONS.md) — Detailed setup & run guide.

---

## UI Screens Overview
1. **Splash Screen** — Pink starburst & 3D logo/character intro.
2. **Admin Login** — Manual credential validation.
3. **Dashboard** — Live KPI counters, Zylu HQ Maps integration, Recent Employees.
4. **Employee Directory** — Search, filters, and green `#16A34A` >5yr active highlight.
5. **Employee Details** — Hero avatar, personal/employment cards, Edit & Delete.
6. **Add / Edit Employee** — E.164 country-code picker (`+91` default) and form validation.
7. **Reports & Profile** — Radial progress rings, department bars, and Logout confirmation.

---

## Setup Instructions

### 1. Laravel Backend & MySQL Database (`backend/`)
Requires **PHP 8.2+**, **Composer**, and **MySQL 8.0+**:
```powershell
cd backend
composer install
copy .env.example .env
php artisan key:generate
```
Update `backend/.env` with your local MySQL credentials (`DB_DATABASE=zylu_employee_management`, `DB_USERNAME`, `DB_PASSWORD`), then run:
```powershell
php artisan migrate --seed
php artisan serve --host=0.0.0.0 --port=8000
```

### 2. Flutter Mobile App
```powershell
flutter pub get
flutter analyze
```
Run connected to your local Laravel API (replace `<YOUR_PC_LAN_IP>` with your machine's LAN IPv4 address for physical Android devices, or `10.0.2.2` for Android Emulator):
```powershell
flutter run --dart-define=API_BASE_URL=http://<YOUR_PC_LAN_IP>:8000/api
```
Build a standalone Android APK (uses built-in offline demo data when `API_BASE_URL` is omitted):
```powershell
flutter build apk --release
```

---

## Testing Instructions
### Flutter Tests
```powershell
flutter test
```
### Laravel PHPUnit Tests
```powershell
cd backend
php artisan test
```

---

## Demo Evaluation Mode
- When running without a live `API_BASE_URL` (e.g., standalone APK), the app automatically uses local in-memory sample employee data so HR reviewers can evaluate all screens, CRUD flows, and the `> 5 years + Active` green highlight rule immediately.
- Seeded demo admin credentials are configured in the database seeder (`backend/database/seeders/`) and documented for local evaluation in `LoginScreen` without exposing any production secrets.
