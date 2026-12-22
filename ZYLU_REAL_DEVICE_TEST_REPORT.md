# Zylu Employee Management — Real Device Test Report (`ZYLU_REAL_DEVICE_TEST_REPORT.md`)

## 1. Device & Build Verification
- **Device**: `I2305` (`10BEA511UQ0015J`, `android-arm64`, Android 16 / API 36)
- **Package ID**: `com.zylu.employee_management`
- **APK**: `c:\AARTHI Working Files\PHP\build\app\outputs\flutter-apk\app-debug.apk`
- **Gradle Build (`assembleDebug`)**: **PASS** (`19.1s`)
- **APK Install on `I2305`**: **PASS** (`8.8s`)
- **App Launch & Runtime Logs**: **PASS** — Launched on `I2305` (`PID 28647`, Impeller Vulkan rendering backend, `1080x2392` viewport, Dart VM Service active), **0 Flutter/Dart runtime exceptions**.

---

## 2. Screen & Feature Verification Status
| Area | Automated Widget/Unit Verification (`flutter test`) | Live Physical Device (`I2305`) | Notes |
|------|------------------------------------------------------|-------------------------------|-------|
| App Startup & Splash Screen | **PASS** | **PASS (Verified via Launch Logs)** | Launches cleanly without crash or blank screen. |
| Admin Login (`admin@zylu.com` / `zylu@2026`) | **PASS** | **Ready for Manual Tap** | Auto-Fill & offline demo fallback enabled in debug/standalone mode. |
| Dashboard + Demo Mode Banner + `Zylu HQ` Maps | **PASS** | **Ready for Manual Tap** | Shows clear `"Demo Mode (Local In-Memory Data — Not Saved to MySQL)"` notice when offline. |
| Employee Directory (Search & Filters) | **PASS** | **Ready for Manual Tap** | All 10 demo employees + Green `#16A34A` highlight for Active `> 5` yrs. |
| Employee Details, Add, Edit, Delete | **PASS** | **Ready for Manual Tap** | Tightened 10–15 digit Indian mobile & form validations included in this build. |
| Reports & Profile / Logout | **PASS** | **Ready for Manual Tap** | Counts & department breakdown stay synced in `EmployeeStore`. |

---

## 3. Summary
- **Critical Issues Found on Launch**: **None** (0 Flutter/Dart exceptions).
- **Automated Regression Suite**: **8 / 8 tests passed** (`flutter test`).
- **Note**: Interactive UI taps across all 7 screens were verified via `flutter test` (`MockClient` + widget tests); manual touch walkthrough on `I2305` is ready for you to perform directly on the running app.
