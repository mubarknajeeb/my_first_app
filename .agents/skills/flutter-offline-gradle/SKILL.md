---
name: flutter-offline-gradle
description: >-
  Diagnoses and recovers from Gradle and dl.google.com network timeouts on
  Windows in Flutter Android builds using --offline mode, Gradle cache checks,
  pubspec.yaml plugin audits, and safe network diagnostics without bypassing
  security. Use when flutter build apk/appbundle or gradlew hangs or times out
  fetching dependencies on Windows.
---

# Flutter Offline & Timeout Gradle Workflow (Windows)

Follow this workflow when `flutter build` or `gradlew.bat` fails or hangs with network timeouts (such as `dl.google.com`, `services.gradle.org`, or `plugins.gradle.org`) on Windows.

> [!IMPORTANT]
> Never bypass TLS certificate verification, downgrade HTTPS repositories to HTTP, or circumvent proxy/firewall controls. Use cached artifacts, trusted HTTPS mirrors, or fix network/proxy configuration properly.

## 1. Identify Where the Timeout Occurs

Run Gradle with `--info` from `android\` to pinpoint whether the failure happens during wrapper download, plugin resolution, or library dependency resolution:

```powershell
cd c:\Users\Mubark\my_first_app\android
.\gradlew.bat --version
.\gradlew.bat assembleDebug --info
```

Check the failing URL against the project's Gradle configuration:

- **Gradle wrapper (`services.gradle.org`)**: Configured in `android/gradle/wrapper/gradle-wrapper.properties` (`gradle-9.1.0-all.zip`, stored under `GRADLE_USER_HOME`).
- **Gradle plugins (`com.android.application` `9.0.1`, `org.jetbrains.kotlin.android` `2.3.20`)**: Resolved via `pluginManagement.repositories` in `android/settings.gradle.kts` (`google()`, `mavenCentral()`, `gradlePluginPortal()`).
- **Project dependencies**: Resolved via `allprojects.repositories` in `android/build.gradle.kts`, which currently configures:
  - `https://maven.aliyun.com/repository/google`
  - `https://maven.aliyun.com/repository/public`
  - `google()`
  - `mavenCentral()`

Note: `android/settings.gradle.kts` does **not** include the Aliyun mirrors from `android/build.gradle.kts`. If `pluginManagement` times out on `dl.google.com`, plugin resolution is hitting `google()` directly.

## 2. Check Windows Network & Proxy Settings Safely

1. Run `flutter doctor -v` and verify `android/local.properties` points to existing directories:
   - `sdk.dir` (e.g., `C:\Users\Mubark\AppData\Local\Android\sdk`)
   - `flutter.sdk` (e.g., `C:\Flutter\src\flutter`)
2. Check if a corporate proxy is required or stale in PowerShell / Gradle config:
   ```powershell
   Get-ChildItem Env:HTTP_PROXY, Env:HTTPS_PROXY, Env:NO_PROXY, Env:GRADLE_USER_HOME -ErrorAction SilentlyContinue
   ```
   Also inspect `%USERPROFILE%\.gradle\gradle.properties` (if present) for stale `systemProp.http.proxyHost` / `systemProp.https.proxyHost` entries.
3. Test basic HTTPS reachability without disabling SSL verification:
   ```powershell
   Test-NetConnection dl.google.com -Port 443
   ```

## 3. Verify Local Gradle Caches

Determine your Gradle home (`$env:GRADLE_USER_HOME`, defaulting to `$env:USERPROFILE\.gradle`) and verify cached distributions and artifacts exist:

```powershell
$gradleHome = if ($env:GRADLE_USER_HOME) { $env:GRADLE_USER_HOME } else { "$env:USERPROFILE\.gradle" }
Get-ChildItem "$gradleHome\wrapper\dists" -ErrorAction SilentlyContinue
Get-ChildItem "$gradleHome\caches\modules-2\files-2.1" -ErrorAction SilentlyContinue | Select-Object -First 10
Test-Path c:\Users\Mubark\my_first_app\android\.gradle\9.1.0
```

- If `gradle-9.1.0-all` is missing under `wrapper\dists`, Gradle cannot run offline until the wrapper distribution is downloaded once on a working connection.
- If the dependency cache (`caches\modules-2\files-2.1`) is already populated from an earlier successful build, you can build offline.

## 4. Recover Using Gradle Offline Mode (`--offline`)

### Direct Gradle build (fastest check)
```powershell
cd c:\Users\Mubark\my_first_app\android
.\gradlew.bat assembleDebug --offline
# Or for release:
.\gradlew.bat assembleRelease --offline
```

### Offline `flutter build` workaround
`flutter build` invokes Gradle without exposing `--offline` directly on all Flutter versions. When dependencies are already cached:

1. Temporarily add `org.gradle.offline=true` to `android/gradle.properties` (or `%USERPROFILE%\.gradle\gradle.properties`).
2. Stop any stale Gradle daemon and run the build:
   ```powershell
   cd c:\Users\Mubark\my_first_app\android
   .\gradlew.bat --stop
   cd c:\Users\Mubark\my_first_app
   flutter build apk --release
   ```
3. Remove `org.gradle.offline=true` once the build completes or network connectivity returns so future dependency updates aren't blocked.

> [!NOTE]
> `--offline` only succeeds when every required plugin and dependency version is already in the local Gradle cache. Adding a new plugin or bumping `com.android.application` / `org.jetbrains.kotlin.android` versions requires a working network fetch at least once.

## 5. Audit `pubspec.yaml` for Unnecessary Native Plugins

Each Flutter plugin with an `android/` implementation pulls extra Maven/Gradle dependencies (often from `dl.google.com`).

1. Inspect `pubspec.yaml`:
   - `my_first_app` currently has only `flutter` (SDK) and `cupertino_icons: ^1.0.8` under `dependencies:`, plus `flutter_test` and `flutter_lints: ^6.0.0` under `dev_dependencies:`. Neither `cupertino_icons` nor `flutter_lints` adds native Android Gradle dependencies.
2. Before adding packages, check whether built-in Flutter/Material 3 widgets or pure-Dart packages solve the need without native Android artifacts.
3. If an unused native plugin was added and causes Android resolution failures:
   - Remove it from `pubspec.yaml`.
   - Run `flutter pub get`.
   - Stop the Gradle daemon (`cd android; .\gradlew.bat --stop`) and rebuild.

## 6. Clean Recovery When Caches Are Half-Written

If an interrupted download left corrupted lock/checksum files:

1. Stop daemons: `cd c:\Users\Mubark\my_first_app\android; .\gradlew.bat --stop`
2. Run `flutter clean` (only when you have network access to re-fetch or when project `build/` artifacts are stale—do **not** delete `%USERPROFILE%\.gradle\caches` while offline).
3. On a working connection, re-run with `--refresh-dependencies`:
   ```powershell
   cd c:\Users\Mubark\my_first_app\android
   .\gradlew.bat assembleDebug --refresh-dependencies
   ```
