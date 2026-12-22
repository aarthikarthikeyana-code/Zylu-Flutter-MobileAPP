# Zylu Employee Management — Android Release Readiness Report (`ZYLU_RELEASE_READINESS_REPORT.md`)

## Android Configuration Audit

| Item | Current Value / Location | Classification | Action Required |
|------|--------------------------|----------------|-----------------|
| Package Name (`applicationId`) | `com.example.zylu_employee_management` (`android/app/build.gradle.kts`) | **Requires Correction** | Change to unique production ID (e.g. `com.zylu.employee_management`). |
| App Name (`android:label`) | `zylu_employee_management` (`android/app/src/main/AndroidManifest.xml`) | **Requires Correction** | Update to `Zylu` or `Zylu Employee Management`. |
| App Icon | Default Flutter `@mipmap/ic_launcher` | **Requires Correction** | Generate and replace with Zylu branded adaptive launcher icons. |
| Release Signing Config | `signingConfigs.getByName("debug")` (`android/app/build.gradle.kts`) | **Requires Correction** | Create release `.jks` keystore and configure `key.properties` (kept out of Git). |
| Cleartext Traffic | `android:usesCleartextTraffic="true"` (`AndroidManifest.xml`) | **Requires Correction** | Remove / set `false` for HTTPS-only production builds. |
| Version & Version Code | `1.0.0+1` (`pubspec.yaml`) | **Ready** | Increment `+buildNumber` for each Play Store / HR release. |
| Permissions & Queries | `INTERNET` + `<queries>` `https` (`AndroidManifest.xml`) | **Ready** | Supports API calls and `Zylu HQ` Google Maps link. |
| Release Build (`flutter build appbundle/apk --release`) | Not executed with production signing/URL | **Not Tested** | Run after signing & HTTPS URL configuration. |
