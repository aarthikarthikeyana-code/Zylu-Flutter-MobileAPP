# Zylu Employee Management — PHP Laravel Backend

## Setup (Requires PHP 8.2+ & Composer)
1. Install dependencies & configure `.env`:
   ```powershell
   cd backend
   composer install
   php artisan key:generate
   ```
2. Configure your database in `.env` (SQLite or MySQL) and run migrations + seeders:
   ```powershell
   php artisan migrate --seed
   ```
3. Start the API server (accessible from Android device on the same LAN):
   ```powershell
   php artisan serve --host=0.0.0.0 --port=8000
   ```
4. Run feature tests:
   ```powershell
   php artisan test
   ```
