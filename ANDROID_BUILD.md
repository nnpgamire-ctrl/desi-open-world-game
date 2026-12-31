# ANDROID BUILD GUIDE — PROJECT INFINITY

## Target Configuration
- **Package ID:** `com.projectinfinity.game`
- **App Display Name:** `Project Infinity`
- **Engine:** Godot 4.3.stable (Official Export Templates)
- **Android SDK:** Compile SDK 34, Target SDK 34, Min SDK 24 (Android 7.0+)
- **Architectures:** `arm64-v8a` (and `armeabi-v7a` optional)
- **Graphics Backend:** Mobile / GLES3 (`gl_compatibility`) for broad Android GPU support
- **JDK:** OpenJDK 17

## Automated CI Build (GitHub Actions)
Workflow: `.github/workflows/build-android.yml`
1. Installs Python, `edge-tts`, and `ffmpeg` to generate all Hindi character voice tracks (`.ogg`) + lip-sync timing manifests (`.lipsync.json`) + procedural SFX WAVs.
2. Installs Godot 4.3.stable + Official Android Export Templates + OpenJDK 17 + Android Command-line Tools (SDK 34, NDK, Build-Tools).
3. Runs headless GDScript validation & automated unit/integration test suite (`godot/tests/run_tests.gd`).
4. Exports `ProjectInfinity-debug.apk` (signed with debug keystore generated in CI, never committed to Git) or release APK/AAB if `ANDROID_KEYSTORE_BASE64` secret is configured.
5. Uploads APK as a downloadable GitHub Actions Artifact and attaches it to tagged GitHub Releases.
