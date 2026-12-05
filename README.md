# MathToon - Mathematics, Physics & Chemistry Story Studio

Flutter Android app that makes silent, formula-led educational video drafts.
Pick a subject, enter a topic, choose 180-300 seconds and vertical 9:16 or
landscape 16:9. The app builds a story outline and renders an MP4 with FFmpeg.

## Build

GitHub Actions: push to `main` (or run **Build MathToon APK** manually). Download
the `mathtoon-release-apks` artifact. Try `app-release.apk` (universal) first.

Local: `flutter pub get && flutter build apk --release`
(Flutter 3.22.3, Java 17). The Gradle wrapper jar is added by Flutter on first build.

## Build fixes included

- `AndroidManifest.xml` uses `android.app.Application`, and the Flutter Gradle
  plugin is applied properly (fixes the `applicationName` placeholder error).
- AGP 8.6.0, Gradle 8.7, Kotlin 1.9.24, compileSdk 35, minSdk 24 (needed by FFmpeg).
- A namespace fallback for older plugins in `android/build.gradle`.
- `ffmpeg_kit_flutter_new` pinned to 3.2.0. Versions before 3.0.0 download their FFmpeg
  .aar from a dead URL at build time and fail to compile.
- Risky dependencies removed (Isar, flutter_appauth, workmanager, secure storage).
- `assets/audio` and `assets/images` contain `.gitkeep` so the folders exist.

## Notes

- The renderer tries text overlay with H.264, then MPEG-4, then a plain background,
  so a missing font or encoder does not stop video creation.
- Release builds are debug-signed. Use your own keystore before publishing.
- Not included yet: animated scenes, YouTube upload, Hugging Face metadata.
