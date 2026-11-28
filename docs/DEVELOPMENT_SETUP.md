# Development Setup & Tooling Guide

This document describes how to set up, build, test, and run the **OfflineBill** (`com.offlinebill.app`) Android application.

---

## 1. Environment Prerequisites

| Tool | Version / Requirement | Notes |
|---|---|---|
| **OS** | Windows 10 / 11, macOS, or Linux | Tested on Windows 11 x64 |
| **Flutter SDK** | 3.50.0 (channel stable) | Pinned framework revision `ab2912035e` |
| **Dart SDK** | 3.14.0 | Bundled with Flutter SDK |
| **Java JDK** | OpenJDK 17 | Eclipse Adoptium Temurin 17 (`JAVA_HOME`) |
| **Android SDK** | API level 36 | `ANDROID_HOME` or `ANDROID_SDK_ROOT` |
| **Android Build Tools** | 36.0.0 | Compatible with Java 17 and AGP |
| **Min Android SDK** | 24 (Android 7.0 Nougat) | Modern SQLite, SAF, Java 17 compatibility |
| **Target Android SDK** | 36 | Configured by the Flutter SDK |
| **App ID / Namespace** | `com.offlinebill.app` | Reverse-domain placeholder |

---

## 2. Verification of Toolchain

Before running or building, verify that the environment meets all requirements:

```bash
flutter doctor -v
```

Ensure all Android licenses have been accepted:

```bash
flutter doctor --android-licenses
```

---

## 3. Dependency Management

Fetch all pinned dependencies:

```bash
flutter pub get
```

### Core Dependencies Pinned in `pubspec.yaml`:
- **State Management:** `flutter_riverpod: 3.5.0`
- **Routing:** `go_router: 18.1.4`
- **Persistence (SQLite):** `drift: 2.35.4`, `sqlite3_flutter_libs: 0.6.0+eol`, `path_provider: 2.1.6`, `path: 1.9.1`
- **UI & Material 3:** `material_ui: ^1.11.1`, `cupertino_icons: 1.0.8`

### Dev Dependencies:
- **Code Generation:** `build_runner: ^2.17.1`, `drift_dev: ^2.35.3`
- **Testing & Analysis:** `flutter_test`, `flutter_lints: 6.0.0`

---

## 4. Running the Application

To launch the app on an Android device, emulator, or desktop target:

```bash
flutter run
```

To list connected devices:

```bash
flutter devices
```

---

## 5. Running Tests and Static Analysis

### Run Static Analysis
Verify that all Dart files pass lint and strict type checks:

```bash
flutter analyze
```

### Run Unit and Widget Tests
Execute all automated test suites:

```bash
flutter test
```

Test organization:
- `test/unit/`: Unit tests for domain logic, theme tokens, logging redaction, and app configuration.
- `test/widget/`: Widget and navigation integration smoke tests.

---

## 6. Drift Code Generation (For Future Milestones)

When Drift tables, DAOs, or queries are created or updated in subsequent milestones, run code generation using `build_runner`:

### Single Run:
```bash
dart run build_runner build --delete-conflicting-outputs
```

### Continuous Watch Mode:
```bash
dart run build_runner watch --delete-conflicting-outputs
```

Generated files (`*.g.dart`) are excluded from lint checks in `analysis_options.yaml`.

---

## 7. Building Android APKs

### Build Debug APK:
```bash
flutter build apk --debug
```
Output path: `build/app/outputs/flutter-apk/app-debug.apk`

### Build Release APK:
```bash
flutter build apk --release
```
Output path: `build/app/outputs/flutter-apk/app-release.apk`

The release build uses the local Android debug key by default. To sign for distribution, configure `android/key.properties` with your release keystore. Keep both files local.

When publishing an APK under GPLv3, provide the corresponding source for that exact build using a GPLv3 redistribution option. See [LICENSE](../LICENSE), section 6.

---

## 8. Offline-First Security & Permissions Policy

Per `TECHNICAL_DECISIONS.md` and `ARCHITECTURE.md`:
- **Zero Internet Requirement:** Release builds (`android/app/src/main/AndroidManifest.xml`) declare **no** `android.permission.INTERNET`. The app operates autonomously without internet access.
- **Privacy-Preserving Logs:** `AppLogger` redacts emails, phone numbers, and secrets, and produces no remote telemetry or network logs.
- **Local Storage:** All databases and documents reside exclusively in app-private local storage.
