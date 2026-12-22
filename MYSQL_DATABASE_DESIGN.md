# Zylu Employee Management — MySQL Database Design (`MYSQL_DATABASE_DESIGN.md`)

- **Database Name**: `zylu_employee_management`
- **Engine / Charset**: `InnoDB` / `utf8mb4` / `utf8mb4_unicode_ci`

> **Note**: `experience_years` and `is_eligible_for_green_highlight` are **never** stored as columns; they are computed dynamically from `joining_date` and `employment_status` in `EmployeeEligibilityService`.

---

## 1. Tables & Schema

### A. `users` (Admin Authentication)
| Column | Type | Constraints / Indexes | Notes |
|--------|------|-----------------------|-------|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY`, `AUTO_INCREMENT` | |
| `name` | `VARCHAR(120)` | `NOT NULL` | e.g., `Zylu HR Admin` |
| `email` | `VARCHAR(180)` | `NOT NULL`, `UNIQUE` | e.g., `admin@zylu.com` |
| `password` | `VARCHAR(255)` | `NOT NULL` | Hashed (`bcrypt` / `argon2id`) |
| `role` | `ENUM('admin', 'hr')` | `NOT NULL`, `DEFAULT 'admin'` | Role-based access |
| `created_at` | `TIMESTAMP` | `NULLABLE` | |
| `updated_at` | `TIMESTAMP` | `NULLABLE` | |

### B. `personal_access_tokens` (Laravel Sanctum)
- Standard Laravel Sanctum table (`id`, `tokenable_type`, `tokenable_id`, `name`, `token` unique, `abilities`, `last_used_at`, `expires_at`, `timestamps`).

### C. `departments`
| Column | Type | Constraints / Indexes | Notes |
|--------|------|-----------------------|-------|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY`, `AUTO_INCREMENT` | |
| `name` | `VARCHAR(120)` | `NOT NULL`, `UNIQUE` | e.g., `Mobile Development`, `IT`, `QA` |
| `created_at` | `TIMESTAMP` | `NULLABLE` | |
| `updated_at` | `TIMESTAMP` | `NULLABLE` | |

### D. `designations`
| Column | Type | Constraints / Indexes | Notes |
|--------|------|-----------------------|-------|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY`, `AUTO_INCREMENT` | |
| `title` | `VARCHAR(120)` | `NOT NULL`, `UNIQUE` | e.g., `Flutter Developer`, `Tech Lead` |
| `created_at` | `TIMESTAMP` | `NULLABLE` | |
| `updated_at` | `TIMESTAMP` | `NULLABLE` | |

### E. `employees`
| Column | Type | Constraints / Indexes | Notes |
|--------|------|-----------------------|-------|
| `id` | `BIGINT UNSIGNED` | `PRIMARY KEY`, `AUTO_INCREMENT` | |
| `employee_code` | `VARCHAR(30)` | `NOT NULL`, `UNIQUE` | e.g., `EMP001` |
| `full_name` | `VARCHAR(150)` | `NOT NULL`, `INDEX` | Searchable |
| `email` | `VARCHAR(180)` | `NOT NULL`, `UNIQUE` | Contact email |
| `phone` | `VARCHAR(30)` | `NOT NULL` | Contact phone |
| `department_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FOREIGN KEY` → `departments(id)` (`ON DELETE RESTRICT`) | |
| `designation_id` | `BIGINT UNSIGNED` | `NOT NULL`, `FOREIGN KEY` → `designations(id)` (`ON DELETE RESTRICT`) | |
| `location` | `VARCHAR(100)` | `NOT NULL`, `DEFAULT 'Bangalore'` | Matches Flutter directory subtitle |
| `joining_date` | `DATE` | `NOT NULL`, `INDEX` | Used for calendar-year eligibility |
| `employment_status` | `ENUM('Active', 'Inactive')` | `NOT NULL`, `DEFAULT 'Active'`, `INDEX` | |
| `profile_image` | `VARCHAR(500)` | `NULLABLE` | Optional avatar URL/path |
| `created_at` | `TIMESTAMP` | `NULLABLE` | |
| `updated_at` | `TIMESTAMP` | `NULLABLE` | |

---

## 2. Eloquent Relationships
- `Department::hasMany(Employee::class)` ↔ `Employee::belongsTo(Department::class)`
- `Designation::hasMany(Employee::class)` ↔ `Employee::belongsTo(Designation::class)`

*(Note: Currently `backend/database/migrations/2026_01_01_000001_create_employees_table.php` uses flat `designation` and `department` string columns and has no `users`, `departments`, or `designations` tables yet. Upgrading to the normalized schema above awaits your approval.)*
