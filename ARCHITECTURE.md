# Zylu Employee Management — System Architecture (`ARCHITECTURE.md`)

## 1. High-Level Architecture
```text
┌──────────────────────────────────────────────────────────┐
│                Flutter Android App (lib/)                │
│                                                          │
│  UI Screens (8 flows) ──► EmployeeStore (ChangeNotifier) │
│                                │                         │
│                                ▼                         │
│                     EmployeeApiService (http)            │
│                      + Offline Seed Fallback             │
└───────────────────────────────┬──────────────────────────┘
                                │ HTTPS / HTTP JSON
                                │ (/api/v1/employees)
                                ▼
┌──────────────────────────────────────────────────────────┐
│              PHP Laravel 11 REST API (backend/)          │
│                                                          │
│  routes/api.php ──► EmployeeController                   │
│                        ├── StoreEmployeeRequest          │
│                        ├── UpdateEmployeeRequest         │
│                        └── EmployeeResource (JSON)       │
│                                │                         │
│                                ▼                         │
│                    Employee (Eloquent Model)             │
└───────────────────────────────┬──────────────────────────┘
                                │ PDO / MySQL
                                ▼
┌──────────────────────────────────────────────────────────┐
│                  MySQL Database                          │
│                  Table: employees                        │
└──────────────────────────────────────────────────────────┘
```

---

## 2. Flutter Layer Breakdown
- **Presentation (`lib/screens/`, `lib/widgets/`)**:
  - Pure UI widgets consuming `EmployeeStore` via `AnimatedBuilder`.
  - Brand tokens centralized in `lib/core/theme/zylu_theme.dart`.
- **State Management (`lib/state/employee_store.dart`)**:
  - Holds `_employees`, `_activeFilter`, `_searchQuery`, `_isLoading`, `_isRemoteSynced`.
  - Computes `totalCount`, `activeCount`, `inactiveCount`, `eligibleCount`, `recentEmployees`, and `filteredEmployees`.
- **Domain Model (`lib/models/employee.dart`)**:
  - Immutable `Employee` entity with `fromJson`, `toJson`, `copyWith`, `yearsOfService()`, and `isEligibleForGreenHighlight()`.
- **Networking (`lib/services/employee_api_service.dart`, `lib/core/config/api_config.dart`)**:
  - `ApiConfig.baseUrl` injected via `--dart-define=API_BASE_URL=...` (defaulting to `http://10.0.2.2:8000/api/v1`).
  - Uses `package:http` with 6-second request timeouts.

---

## 3. Laravel & MySQL Layer Breakdown
- **Controller (`backend/app/Http/Controllers/Api/EmployeeController.php`)**:
  - Handles `index`, `store`, `show`, `update`, `destroy`, and `stats`.
  - Resolves employees by either `employee_code` (`EMP001`) or numeric `id`.
- **Validation (`StoreEmployeeRequest`, `UpdateEmployeeRequest`)**:
  - Enforces unique `email` and `employee_code`, valid `joining_date <= today`, and boolean `is_active`.
- **Eligibility Parity**:
  - Both Flutter (`Employee.yearsOfService`) and Laravel (`Employee::yearsOfService` via Carbon `diffInYears`) compute **completed calendar years** without 365-day approximations.
