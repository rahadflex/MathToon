# MathToon - Math Story Studio

A Flutter Android project for creating silent, formula-led math story video drafts and preparing a YouTube workflow.

## Important scope and integration notes

This repository is a functional starter implementation of the core local workflow, not a certified production YouTube automation service. Before publishing, complete the integration work listed below and test on the exact Huawei device/Android build. The app deliberately does not pretend that YouTube authorization, resumable upload recovery, thumbnail generation, analytics, or background upload are complete when they require account credentials and end-to-end testing.

The current renderer creates an MP4 with a black background and a centered formula using FFmpeg. It does not yet draw the complete animated stickman storyboard or create the two thumbnail variants described in the product specification. The story engine creates and persists randomized story combinations locally. AI metadata generation is available as an API service class but is not wired to the UI. The upload service implements the YouTube resumable-session initiation and transfer path; OAuth PKCE and token refresh still need to be connected to the app flow.

## Requirements

- Flutter 3.22.0 / Dart 3.4+
- Android SDK and Java 17 for local builds
- A GitHub repository with Actions enabled for APK builds

## Build on GitHub

1. Create a new GitHub repository.
2. Upload the entire contents of this project (including the hidden `.github` directory).
3. Ensure the default branch is named `main`.
4. Open **Actions** and enable workflows if GitHub asks.
5. Push a commit or use **Run workflow**.
6. Wait for `Build MathToon APK` to finish.
7. Open the created GitHub Release and download the APK matching the device architecture. If unsure, use the universal APK from a non-split build; this workflow currently publishes split APKs.
8. On Huawei, allow installation from the browser/file manager used to open the APK, then install.

## Local build

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter build apk --release
```

## Hugging Face token

1. Create an account at https://huggingface.co/.
2. Open Settings → Access Tokens.
3. Create a token with the minimum permissions needed for inference.
4. Paste it into MathToon → More → Settings.
5. Keep the token private. Do not commit it to GitHub.

Model access, provider terms, rate limits, and availability can change. The included AI service must be connected to a supported model endpoint and tested with your chosen account.

## YouTube API and OAuth

1. Open https://console.cloud.google.com/.
2. Create a Google Cloud project.
3. Enable **YouTube Data API v3**.
4. Configure the OAuth consent screen and add your Google account as a test user while the app is in testing.
5. Create an OAuth client appropriate for an installed Android application.
6. Configure the exact redirect URI/package signing details required by your OAuth client.
7. Enter the client ID, client secret (if issued for your client type), and redirect URI in Settings.
8. Complete OAuth authorization in the app after the OAuth flow has been integrated and verified.

The current source includes the AppAuth dependency and a YouTube resumable-upload service, but it does not yet contain a complete PKCE sign-in/refresh-token lifecycle or an in-app upload approval screen. Do not place OAuth secrets in source code or GitHub commits. YouTube API quota and platform policies apply.

## Video and music

- Output target: H.264 MP4, 30 FPS, 1080p, 9:16 or 16:9.
- Duration is selected per video and validated to 180–300 seconds.
- The app's current basic render is silent. Add only music that you have permission to redistribute inside the APK.
- `assets/audio/README.md` explains the licensing requirement. No copyrighted music is bundled.

## Huawei / no Google Play Services

The project does not use `google_sign_in` or require Google Play Services for its app-level sign-in implementation. However, the chosen FFmpeg, notification, background-work, secure-storage and OAuth plugins must still be validated against the device's Android version and Huawei firmware. A successful GitHub build alone does not prove runtime compatibility.

## Data and privacy

Secrets are stored using `flutter_secure_storage`. Video/topic/story data is stored in Isar in the app-private documents directory. Uninstalling the app may remove local data; export/restore is not implemented in this version. Review all third-party API privacy terms before use.
