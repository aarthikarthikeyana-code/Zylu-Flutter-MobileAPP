# Zylu Laravel Backend Setup (`BACKEND_SETUP.md`)

## Prerequisites
- **PHP** `>= 8.2` (with `pdo_mysql`, `mbstring`, `openssl`, `tokenizer`, `xml`, `ctype`, `json` extensions)
- **Composer** `>= 2.x`
- **MySQL** `>= 8.0`

## Installation & Startup
1. Install PHP dependencies and initialize Laravel:
   ```powershell
   cd backend
   composer install
   copy .env.example .env
   php artisan key:generate
   ```
2. Configure MySQL in `.env` (see `DATABASE_SETUP.md`) and run migrations + seeders:
   ```powershell
   php artisan migrate --seed
   ```
3. Run unit & feature tests:
   ```powershell
   php artisan test
   ```
4. Start the API server for Flutter on your LAN:
   ```powershell
   php artisan serve --host=0.0.0.0 --port=8000
   ```
