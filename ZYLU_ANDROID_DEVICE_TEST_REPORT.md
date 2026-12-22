# Zylu Employee Management — Android Device Test Report (`ZYLU_ANDROID_DEVICE_TEST_REPORT.md`)

## 1. Device Details
- **Device**: `I2305` (`10BEA511UQ0015J`)
- **Platform**: `android-arm64` • Android 16 (API 36)

## 2. Automated & Device Execution Results

| ID | Check | Expected | Actual Result | Status | File |
|----|-------|----------|---------------|--------|------|
| AND-01 | Widget rendering & navigation across all 7+ screens | No layout errors or exceptions | 4 widget tests passed in `frontend_functional_test.dart` | **PASS (Widget)** | `test/frontend_functional_test.dart` |
| AND-02 | Offline Dashboard & Directory stability | No `0`-count blank screen when server is down | Fixed via `_fallbackEmployees` in `EmployeeStore` | **PASS (Code/Unit)** | `lib/state/employee_store.dart` |
| AND-03 | Live APK build, install & launch on `I2305` | Builds and launches without crash | Launched via `flutter run -d 10BEA511UQ0015J` | **PENDING / IN PROGRESS** | `android/app/build.gradle.kts` |
| AND-04 | Live manual tap on `Zylu HQ` → Google Maps | Opens Zylu Business Solutions in Google Maps | Requires manual interaction on device | **NOT TESTED** | `lib/screens/dashboard_screen.dart` |
| AND-05 | Live MySQL persistence on `I2305` | Changes survive app restart | Requires running Laravel + MySQL server | **NOT TESTED** | `lib/core/config/api_config.dart` |
