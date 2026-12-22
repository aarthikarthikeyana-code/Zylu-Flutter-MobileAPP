# Zylu Employee Management — REST API Documentation (`API_DOCUMENTATION.md`)

Base URL: `http://<HOST>:8000/api`

## Endpoints

### 1. Dashboard Summary
- **GET** `/api/dashboard`
- **Response (`200 OK`)**:
```json
{
  "success": true,
  "data": {
    "total_employees": 10,
    "active_employees": 7,
    "inactive_employees": 3,
    "eligible_employees": 3
  }
}
```

### 2. List Employees (Paginated + Search & Filters)
- **GET** `/api/employees`
- **Query Parameters**:
  - `search` (optional): matches `full_name` or `employee_code`
  - `status` (optional): `Active` or `Inactive`
  - `eligible` (optional): `true` / `1` (returns only Active employees with > 5 completed calendar years)
  - `page` (optional, default `1`)
  - `per_page` (optional, default `15`, max `100`)
- **Response (`200 OK`)**:
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "employee_code": "EMP001",
      "full_name": "Aarthi Karthikeyan",
      "email": "aarthi@zylu.com",
      "phone": "+91 9876543210",
      "designation": "Flutter Developer",
      "department": "Mobile Development",
      "joining_date": "2020-09-22",
      "employment_status": "Active",
      "profile_image": null,
      "experience_years": 6,
      "experience_display": "6 Years",
      "is_eligible_for_green_highlight": true,
      "created_at": "2026-12-22T06:00:00+00:00",
      "updated_at": "2026-12-22T06:00:00+00:00"
    }
  ],
  "meta": {
    "current_page": 1,
    "per_page": 15,
    "total": 10,
    "last_page": 1
  }
}
```

### 3. Get Employee Details
- **GET** `/api/employees/{id}`
- **Response (`200 OK` / `404 Not Found`)**

### 4. Create Employee
- **POST** `/api/employees`
- **Body**:
```json
{
  "employee_code": "EMP011",
  "full_name": "Divya Krishnan",
  "email": "divya@zylu.com",
  "phone": "+91 9998887776",
  "designation": "Flutter Developer",
  "department": "Mobile Development",
  "joining_date": "2020-01-10",
  "employment_status": "Active",
  "profile_image": null
}
```
- **Response (`201 Created` / `422 Unprocessable Entity`)**

### 5. Update Employee
- **PUT** `/api/employees/{id}`
- **Response (`200 OK` / `404 Not Found` / `422 Unprocessable Entity`)**

### 6. Delete Employee
- **DELETE** `/api/employees/{id}`
- **Response (`200 OK` / `404 Not Found`)**
