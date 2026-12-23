# Zylu Employee Management — GitHub Repository Cleanup Audit (`ZYLU_GITHUB_CLEANUP_AUDIT.md`)

> **Audit Status**: Read-only inspection complete. **No files were deleted or modified** during this audit.

---

## 1. Files Safe to Remove

### A. Tracked Unused Binary / IDE Files (Safe to `git rm` & Delete)
| File | Size | Verification |
|---|---|---|
| `e5cb2331-0fdb-495e-8585-10e09aa73f23.png` | `1.74 MB` | Tracked in Git (`git ls-files`); **0 references** in `lib/`, `test/`, `android/`, `backend/`, or `pubspec.yaml`. |
| `zylu_employee_management.iml` | `859 B` | IntelliJ/Android Studio local module file (already covered by `*.iml` in `.gitignore`, untracked). |
| `android/zylu_employee_management_android.iml` | `1.63 KB` | IntelliJ/Android Studio local module file (covered by `*.iml` in `.gitignore`). |

### B. Redundant Intermediate AI-Phase Reports (Tracked in Git — Cluttering Repo Root)
The root directory currently contains **50+ markdown files** from intermediate audit, bug-fix, hosting-comparison, and sprint-validation passes. For a clean HR/recruiter GitHub submission, the following intermediate reports can be safely removed (or archived) while keeping the core spec, architecture, API, and run instructions:
- `API_TESTING_REPORT.md`, `API_TEST_RESULTS.md`, `DATABASE_MIGRATION_REPORT.md`, `FLUTTER_API_INTEGRATION.md`, `FLUTTER_BACKEND_INTEGRATION_PLAN.md`, `FRONTEND_AUDIT.md`, `LARAVEL_IMPLEMENTATION_REPORT.md`, `NEXT_DEVELOPMENT_STEPS.md`
- `ZYLU_3D_UI_DESIGN_PLAN.md`, `ZYLU_3D_UI_IMPLEMENTATION_REPORT.md`, `ZYLU_ANDROID_DEVICE_TEST_REPORT.md`, `ZYLU_ANDROID_RUN_REPORT.md`, `ZYLU_ANIMATION_IMPLEMENTATION_REPORT.md`, `ZYLU_ANIMATION_TEST_REPORT.md`, `ZYLU_API_SECURITY_TEST_REPORT.md`, `ZYLU_CINEMATIC_SPLASH_FINAL_REPORT.md`, `ZYLU_DATABASE_VALIDATION_REPORT.md`, `ZYLU_DEPLOYMENT_CHECKLIST.md`, `ZYLU_DEPLOYMENT_PLAN.md`, `ZYLU_DEPLOYMENT_PREPARATION_REPORT.md`, `ZYLU_E2E_TEST_REPORT.md`, `ZYLU_FINAL_BUG_FIX_REPORT.md`, `ZYLU_FRONTEND_FINAL_VALIDATION.md`, `ZYLU_FRONTEND_FIX_REPORT.md`, `ZYLU_FRONTEND_TEST_REPORT.md`, `ZYLU_HOSTING_COMPARISON.md`, `ZYLU_HOSTING_COST_ESTIMATE.md`, `ZYLU_LIVE_API_TEST_REPORT.md`, `ZYLU_PHONE_COUNTRY_CODE_UPDATE_REPORT.md`, `ZYLU_PREMIUM_SPLASH_ANIMATION_REPORT.md`, `ZYLU_PRODUCTION_ARCHITECTURE.md`, `ZYLU_PRODUCTION_BLOCKER_FIX_REPORT.md`, `ZYLU_PRODUCTION_DEPLOYMENT_REPORT.md`, `ZYLU_PRODUCTION_READINESS_REPORT.md`, `ZYLU_REAL_DEVICE_TEST_REPORT.md`, `ZYLU_REGRESSION_TEST_REPORT.md`, `ZYLU_RELEASE_READINESS_REPORT.md`, `ZYLU_REMAINING_ISSUES.md`, `ZYLU_SECURITY_AUDIT_REPORT.md`, `ZYLU_SECURITY_FIX_REPORT.md`, `ZYLU_SERVER_CONFIGURATION.md`, `ZYLU_SPLASH_LAYOUT_AND_ANIMATION_FIX_REPORT.md`, `ZYLU_SPLASH_SCREEN_ANIMATION_REPORT.md`, `ZYLU_UI_REGRESSION_TEST_REPORT.md`, `ZYLU_UPDATED_FEATURE_TEST_REPORT.md`, `ZYLU_UPLOADED_SPLASH_ANIMATION_REPORT.md`

### C. Local Build & Cache Artifacts (Untracked — Clean Locally Before Archiving/Zipping, Keep Excluded in `.gitignore`)
- `build/` (includes `app-debug.apk`, `zylu-flutter-app-version1.apk`, `version2.apk`, `version3.apk`, Gradle intermediates)
- `.dart_tool/`, `.flutter-plugins-dependencies`, `.idea/`
- `android/.gradle/`, `android/.kotlin/`

---

## 2. Files That Must Be Retained

### Flutter Frontend & Tests
- `lib/` (all 16 Dart files: `main.dart`, `core/config/api_config.dart`, `core/theme/zylu_theme.dart`, `core/utils/country_phone.dart`, `models/employee.dart`, `services/employee_api_service.dart`, `state/employee_store.dart`, all 9 screens in `lib/screens/`, all 5 widgets in `lib/widgets/`)
- `test/` (`employee_test.dart`, `frontend_functional_test.dart`, `splash_cinematic_test.dart`)
- `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, `.metadata`, `.gitignore`
- `scripts/build_release.ps1`

### Runtime Assets (All 4 Verified Referenced)
- `assets/images/splash_character.jpg` (used in `lib/screens/splash_screen.dart`)
- `assets/images/zylu_official_logo.png` (used in `lib/widgets/zylu_logo.dart`)
- `assets/images/dashboard_building.jpg` (used in `lib/screens/dashboard_screen.dart`)
- `assets/images/add_employee_3d.jpg` (used in `lib/screens/add_employee_screen.dart`)

### Android & Platform Configuration
- `android/` (`build.gradle.kts`, `settings.gradle.kts`, `gradle.properties`, `gradlew`, `gradlew.bat`, `gradle/wrapper/`, `app/build.gradle.kts`, `app/src/`, `app/src/main/res/mipmap-*/ic_launcher.png`)
- `ios/`, `web/`, `macos/`, `linux/`, `windows/` (standard Flutter platform targets)

### Laravel Backend & Core HR Documentation
- `backend/` (`app/`, `bootstrap/`, `config/`, `database/`, `routes/`, `tests/`, `composer.json`, `.env.example`, `API_DOCUMENTATION.md`, `BACKEND_SETUP.md`, `DATABASE_SETUP.md`, `README.md`)
- Core root documentation requested by HR:
  - `README.md`, `SPEC.md`, `ARCHITECTURE.md`, `FINAL_RUN_INSTRUCTIONS.md`
  - `LARAVEL_BACKEND_ARCHITECTURE.md`, `MYSQL_DATABASE_DESIGN.md`, `REST_API_SPECIFICATION.md`

---

## 3. Sensitive Files Requiring Protection

| File / Pattern | Current Status | Action Required |
|---|---|---|
| `android/local.properties` | Exists locally; ignored by `android/.gitignore` | **Keep untracked** (contains machine-specific Android/Flutter SDK paths). Do not delete locally. |
| `backend/.env` | Not present locally; ignored by `.gitignore` (`/backend/.env`) | Never commit real DB passwords or `APP_KEY`. Keep `backend/.env.example` only. |
| `android/key.properties`, `*.jks`, `*.keystore` | Not present locally; ignored by `.gitignore` | Keep ignored so release signing keys are never committed. |
| `lib/screens/login_screen.dart` | Contains `demoEmail` / `demoPassword` (`admin@zylu.com` / `zylu@2026`) | **Intentional** demo credentials for HR evaluation (not a production secret). |

---

## 4. Dependencies That Can Be Removed

### `pubspec.yaml`
| Dependency | Usage Check | Recommendation |
|---|---|---|
| `cupertino_icons: ^1.0.8` | **0 references** in `lib/` or `test/` (`CupertinoIcons` not used anywhere). | **Safe to remove** (run `flutter pub get` + `flutter test` after removal). |
| `http: ^1.2.2` | Used in `employee_api_service.dart` & tests. | **Retain** |
| `url_launcher: ^6.3.1` | Used in `dashboard_screen.dart` (Zylu HQ Google Maps). | **Retain** |

### `backend/composer.json`
- `php: ^8.2`, `laravel/framework: ^11.0`, `laravel/sanctum: ^4.0`, `phpunit/phpunit: ^11.0` — **All required; retain all**.

---

## 5. Potential Risks
1. **Deleting `android/local.properties` locally** would require running `flutter pub get` before the next Android build; keep it locally and rely on `android/.gitignore` to exclude it from Git.
2. **Deleting `pubspec.lock`** is NOT recommended for recruiter evaluation, as keeping it guarantees reproducible dependency resolution.
3. **Removing `cupertino_icons`** requires updating `pubspec.lock` via `flutter pub get` and re-running `flutter test` to confirm zero regressions.
4. **Deleting `ZYLU_*.md` reports** only removes historical AI audit logs; all code, specs (`SPEC.md`), architecture (`ARCHITECTURE.md`), and run instructions (`FINAL_RUN_INSTRUCTIONS.md`, `README.md`) remain intact.

---

## 6. Recommended `.gitignore` Updates
Add the following entries to root `.gitignore` to prevent accidental commits if Laravel dependencies, PHPUnit caches, or APKs are generated locally:
```gitignore
# Build outputs & packages
*.apk
*.aab
android/.kotlin/

# Laravel dependencies & caches
/backend/vendor/
/backend/.phpunit.cache/
/backend/storage/*.key
```

---

**Next Step**: Awaiting your approval before executing any file removals, `.gitignore` updates, or `pubspec.yaml` cleanup.
