# MySQL Database Setup (`DATABASE_SETUP.md`)

## 1. Create Database
Log in to MySQL 8.0+ and run:
```sql
CREATE DATABASE IF NOT EXISTS zylu_employee_management
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
```

## 2. Configure `backend/.env`
```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=zylu_employee_management
DB_USERNAME=root
DB_PASSWORD=your_password
```

## 3. Run Migrations & Seeders
```powershell
cd backend
php artisan migrate
php artisan db:seed --class=EmployeeSeeder
```

## 4. `employees` Table Schema
- `id` — `BIGINT UNSIGNED` Primary Key (`AUTO_INCREMENT`)
- `employee_code` — `VARCHAR(30)` `UNIQUE`
- `full_name` — `VARCHAR(150)` `INDEX`
- `email` — `VARCHAR(180)` `UNIQUE`
- `phone` — `VARCHAR(30)`
- `designation` — `VARCHAR(120)`
- `department` — `VARCHAR(120)` `INDEX`
- `joining_date` — `DATE` `INDEX`
- `employment_status` — `ENUM('Active', 'Inactive')` `DEFAULT 'Active'` `INDEX`
- `profile_image` — `VARCHAR(255)` `NULLABLE`
- `created_at`, `updated_at` — `TIMESTAMP`
