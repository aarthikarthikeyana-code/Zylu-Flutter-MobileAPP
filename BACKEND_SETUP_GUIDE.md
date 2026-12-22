# Backend Setup Guide (`BACKEND_SETUP_GUIDE.md`)

## 1. Prerequisites
- **PHP** `>= 8.2` (with `pdo_mysql`, `mbstring`, `openssl`, `tokenizer`, `xml`, `ctype`, `json`)
- **Composer** `>= 2.x`
- **MySQL** `>= 8.0` (e.g., via XAMPP, Laragon, or standalone MySQL Server)

## 2. Database Creation
```sql
CREATE DATABASE IF NOT EXISTS zylu_employee_management
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
```

## 3. Laravel Setup & Startup
```powershell
cd backend
composer install
copy .env.example .env
php artisan key:generate
```
Update `DB_USERNAME` and `DB_PASSWORD` in `backend/.env`, then run:
```powershell
php artisan install:api
php artisan migrate --seed
php artisan test
php artisan serve --host=0.0.0.0 --port=8000
```

## 4. Verify Endpoints Locally
- `POST http://127.0.0.1:8000/api/login` with `{"email":"admin@zylu.com","password":"zylu@2026"}`
- `GET http://127.0.0.1:8000/api/dashboard` (with `Authorization: Bearer <token>`)
- `GET http://127.0.0.1:8000/api/employees` (with `Authorization: Bearer <token>`)
