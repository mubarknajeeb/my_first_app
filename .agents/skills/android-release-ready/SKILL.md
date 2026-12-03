---
name: android-release-ready
description: >-
  Step-by-step Android release readiness checklist for my_first_app covering
  applicationId, SDK versions, release signing, manifest permissions, and
  Flutter release build verification. Use when preparing my_first_app for
  Android release, Play Store submission, or auditing android/ Gradle config.
---

# Android Release Readiness Checklist (`my_first_app`)

Use this checklist before building or distributing a release APK or Android App Bundle (`.aab`) for `my_first_app`.

## 1. Replace Placeholder Application ID & Check App Metadata

In `android/app/build.gradle.kts`, update the template placeholder before publishing (Play Store rejects `com.example.*` IDs, and `applicationId` cannot be changed after first upload):

- **`applicationId`**: Currently `"com.example.my_first_app"` (`defaultConfig.applicationId`) — set to your unique reverse-domain ID (e.g., `"com.yourorg.myfirstapp"`).
- **`namespace`**: Currently `"com.example.my_first_app"` — keep aligned with your package/Kotlin source namespace if refactored.
- **App label & icon**: In `android/app/src/main/AndroidManifest.xml`, verify `android:label="my_first_app"` and `android:icon="@mipmap/ic_launcher"` match the intended user-facing name and launcher icons under `android/app/src/main/res/mipmap-*`.

## 2. Verify Version & Build Number

In `pubspec.yaml`:

- Current value: `version: 1.0.0+1`
  - `1.0.0` maps to `flutter.versionName` (`versionName` in `android/app/build.gradle.kts`).
  - `1` maps to `flutter.versionCode` (`versionCode` in `android/app/build.gradle.kts`).
- Increment the build number (`+<code>`) on every store upload, or override per build with `--build-name` and `--build-number`.

## 3. Confirm SDK, Java, Kotlin & Gradle Toolchain

Verify the active configuration across `android/`:

- `android/app/build.gradle.kts`:
  - `compileSdk = 37`
  - `minSdk = flutter.minSdkVersion`
  - `targetSdk = flutter.targetSdkVersion`
  - `ndkVersion = flutter.ndkVersion`
  - `compileOptions`: `JavaVersion.VERSION_17` (source & target)
  - `kotlin.compilerOptions.jvmTarget`: `JvmTarget.JVM_17`
- `android/settings.gradle.kts`:
  - `dev.flutter.flutter-plugin-loader` `1.0.0`
  - `com.android.application` `9.0.1`
  - `org.jetbrains.kotlin.android` `2.3.20`
- `android/gradle/wrapper/gradle-wrapper.properties`:
  - `distributionUrl=https\://services.gradle.org/distributions/gradle-9.1.0-all.zip`
- `android/gradle.properties`:
  - `android.useAndroidX=true`
  - `org.gradle.jvmargs=-Xmx8G -XX:MaxMetaspaceSize=4G -XX:ReservedCodeCacheSize=512m -XX:+HeapDumpOnOutOfMemoryError`

Ensure `android/local.properties` points to valid local `sdk.dir` and `flutter.sdk` paths on the build machine.

## 4. Configure Release Signing (Replace Debug Signing)

Currently, `android/app/build.gradle.kts` signs release builds with the debug key:

```kotlin
buildTypes {
    release {
        signingConfig = signingConfigs.getByName("debug")
    }
}
```

Before releasing:

1. Generate an upload keystore (keep it backed up and out of Git):
   ```powershell
   keytool -genkey -v -keystore android/app/upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Create `android/key.properties` with `storePassword`, `keyPassword`, `keyAlias`, and `storeFile`.
   - Confirm `android/.gitignore` already ignores `key.properties`, `**/*.keystore`, and `**/*.jks` (never commit secrets or keystores).
3. Load `key.properties` in `android/app/build.gradle.kts`, define `signingConfigs.create("release")`, and set `buildTypes.release.signingConfig = signingConfigs.getByName("release")`.

## 5. Audit `AndroidManifest.xml` & Permissions

Review `android/app/src/main/AndroidManifest.xml`:

- Confirm `MainActivity` has `android:exported="true"`, `android:launchMode="singleTop"`, and `<meta-data android:name="flutterEmbedding" android:value="2" />`.
- Confirm `<queries>` only includes required intents (currently `ACTION_PROCESS_TEXT` with `text/plain`).
- Note that `<uses-permission android:name="android.permission.INTERNET"/>` is currently only in `android/app/src/debug/AndroidManifest.xml` and `android/app/src/profile/AndroidManifest.xml`—not in `main`. Keep it omitted if the app stays offline-only; add it to `main` only if release features require network access.

## 6. Pre-Release Checks & Build Commands

Run static checks and tests from the project root (`c:\Users\Mubark\my_first_app`):

```powershell
flutter pub get
flutter analyze
flutter test
```

Build release artifacts:

- **Google Play App Bundle (`.aab`, recommended for Play Store)**:
  ```powershell
  flutter build appbundle --release
  ```
  Output: `build/app/outputs/bundle/release/app-release.aab`

- **Release APK (for direct sideload/QA testing)**:
  ```powershell
  flutter build apk --release
  # Or smaller per-ABI APKs:
  flutter build apk --release --split-per-abi
  ```
  Output: `build/app/outputs/flutter-apk/`

Verify the signed release output before distribution:

1. Confirm the release artifact is NOT signed with the Android debug certificate (e.g., `keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab` or `apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk`).
2. Install and smoke-test the release build on a physical device or emulator (`flutter install --release`).
