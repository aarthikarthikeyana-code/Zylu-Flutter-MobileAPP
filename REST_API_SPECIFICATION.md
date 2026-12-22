# Zylu Employee Management — REST API Specification (`REST_API_SPECIFICATION.md`)

**Base URL**: `http://<HOST>:8000/api`  
**Headers**: `Accept: application/json`, `Content-Type: application/json`, `Authorization: Bearer <token>` (for protected routes)

---

## 1. Authentication & Profile *(Proposed — Not Yet Implemented)*

### `POST /api/login`
- **Body**: `{ "email": "admin@zylu.com", "password": "zylu@2026" }`
- **Validation**: `email` required/email, `password` required/string.
- **200 OK**: `{ "success": true, "data": { "token": "...", "user": { "id": 1, "name": "Zylu HR Admin", "email": "admin@zylu.com", "role": "admin" } } }`
- **401 Unauthorized**: `{ "success": false, "message": "Invalid credentials." }`

### `POST /api/logout`
- **Auth**: `Bearer <token>`
- **200 OK**: `{ "success": true, "message": "Logged out successfully." }`

### `GET /api/profile`
- **Auth**: `Bearer <token>`
- **200 OK**: `{ "success": true, "data": { "id": 1, "name": "Zylu HR Admin", "email": "admin@zylu.com", "role": "admin" } }`

---

## 2. Dashboard & Reports

### `GET /api/dashboard` *(Draft exists in `backend/`)*
- **200 OK**:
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

### `GET /api/reports` *(Proposed — Not Yet Implemented)*
- **200 OK**:
```json
{
  "success": true,
  "data": {
    "total_employees": 10,
    "active_employees": 7,
    "eligible_employees": 3,
    "active_rate_percent": 70,
    "departments": [
      { "department": "Mobile Development", "count": 2 },
      { "department": "QA", "count": 2 }
    ]
  }
}
```

---

## 3. Employees CRUD, Search & Filters *(Draft exists in `backend/`)*

### `GET /api/employees`
- **Query Params**:
  - `search` (matches `full_name` or `employee_code`)
  - `status` (`Active` | `Inactive`)
  - `eligible` (`true` | `1` — returns only `Active` with `> 5` completed calendar years)
  - `page` (default `1`), `per_page` (default `15`, max `100`)
- **200 OK**: `{ "success": true, "data": [ ...EmployeeResource ], "meta": { "current_page": 1, "per_page": 15, "total": 10, "last_page": 1 } }`

### `GET /api/employees/{id}`
- **200 OK**: `{ "success": true, "data": { ...EmployeeResource } }`
- **404 Not Found**: `{ "success": false, "message": "Employee not found." }`

### `POST /api/employees`
- **Body**: `employee_code`, `full_name`, `email`, `phone`, `designation`, `department`, `location`, `joining_date` (`YYYY-MM-DD`, `<= today`), `employment_status` (`Active` | `Inactive`), `profile_image` (nullable).
- **201 Created**: `{ "success": true, "message": "Employee created successfully.", "data": { ...EmployeeResource } }`
- **422 Unprocessable Entity**: `{ "message": "...", "errors": { "email": ["The email has already been taken."] } }`

### `PUT /api/employees/{id}`
- **Body**: Same fields as `POST` (`sometimes` required for partial updates).
- **200 OK** / **404 Not Found** / **422 Unprocessable Entity**.

### `DELETE /api/employees/{id}`
- **200 OK**: `{ "success": true, "message": "Employee deleted successfully." }`
- **404 Not Found** / **500 Server Error**.
