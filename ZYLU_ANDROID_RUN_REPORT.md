# Zylu Employee Management — Android Run & Debug APK Report (`ZYLU_ANDROID_RUN_REPORT.md`)

## 1. Build & Verification Status
- **Flutter Analyze**: **0 errors** (15 `material.dart` deprecation info notices in Flutter `3.50.4`).
- **Flutter Test Suite**: **8 / 8 tests passed** (`test/employee_test.dart`, `test/frontend_functional_test.dart`).
- **Debug APK Build (`flutter build apk --debug`)**: **SUCCEEDED** (built in 91.0s).
- **Exact Debug APK Path**: `c:\AARTHI Working Files\PHP\build\app\outputs\flutter-apk\app-debug.apk`
- **Physical Android Device Status**: **Not connected via USB during this build** (`flutter devices` detected only `Windows`, `Chrome`, and `Edge`), so this new debug APK has **not** been launched on your physical Android device yet.

---

## 2. Issues Fixed & Demo Mode Safeguards
1. **Clear Demo Mode Identification (`lib/screens/dashboard_screen.dart`)**:
   - Added a subtle, non-intrusive banner when `store.isOfflineMode` is `true`: `"Demo Mode (Local In-Memory Data — Not Saved to MySQL)"` so demo data never falsely implies permanent database persistence.
2. **Offline / Standalone Resilience (`lib/core/config/api_config.dart`, `lib/state/employee_store.dart`)**:
   - When the live Laravel backend is unreachable, `EmployeeStore` falls back cleanly to the 10-employee local dataset (`EMP001`–`EMP010`) without crashing or showing `0` stats.
   - All 7+ screens (Splash, Login, Dashboard, Directory, Details, Add/Edit, Reports, Profile) and `Zylu HQ` Google Maps navigation remain intact.

---

## 3. Remaining Issues
- **No Permanent Local Disk Persistence**: In Demo Mode, added/edited/deleted employees are stored in memory for the current session and reset when the app is closed.
- **Live Laravel + MySQL Backend**: Not running on this PC (PHP/Composer/MySQL not installed).

---

## 4. Instructions to Install & Run on Your Android Device
1. **Connect your Android phone** via USB with **USB Debugging** enabled, then run:
   ```powershell
   $env:Path = "C:\Users\Admin\Downloads\flutter_windows_3.50.4-stable\flutter\bin;" + $env:Path
   flutter install
   ```
   *(Or run `flutter run` directly to attach and launch the app.)*
2. **Or install manually**: Copy `build\app\outputs\flutter-apk\app-debug.apk` to your phone and tap it to install.
3. **Sign in** using `admin@zylu.com` / `zylu@2026` (or tap **Auto-Fill**).
