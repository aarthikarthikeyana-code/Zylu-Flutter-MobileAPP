# API Integration Test Results (`API_TEST_RESULTS.md`)

## 1. Automated Flutter Tests (`test/employee_test.dart`)
Executed with `flutter test` using `MockClient` (`package:http/testing.dart`):
- **Passed**: `Uses backend is_eligible_for_green_highlight without local recalc`
- **Passed**: `Loads dashboard, employees, search, filter, and CRUD via API` (tested `GET /api/dashboard`, `GET /api/employees`, `POST /api/employees`, `PUT /api/employees/{id}`, `DELETE /api/employees/{id}`)
- **Passed**: `Parses Laravel 422 validation errors into ApiException`
- **Total**: **3 / 3 tests passed**.

## 2. Live Backend & MySQL Connectivity Status
- **Not Verified Live**: PHP, Composer, and MySQL are not installed on this Windows machine (`http://192.168.1.7:8000/api/dashboard` returned connection refused).
- Live end-to-end verification against MySQL requires starting the Laravel server (`php artisan serve --host=0.0.0.0 --port=8000`) in `backend/` on a machine with PHP 8.2+ and MySQL 8.0+.
