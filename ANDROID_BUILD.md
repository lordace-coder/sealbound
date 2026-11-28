# Android builds on GitHub

The Sealbound repository contains `.github/workflows/android.yml`, adapted from Zodiac's Android action. It imports and tests the game, installs Java 17 / Android 36 / build tools 36.1.0 / Godot 4.7.2, caches Android templates, exports the APK, and uploads `sealbound-android` for 30 days. A main-branch game change, pull request, or manual Run workflow starts it. The Android job waits for game tests to pass.

Open https://github.com/lordace-coder/sealbound → Actions → Sealbound Android build → Run workflow. Open its completed run and download `sealbound-android` under Artifacts. Unzip and install `sealbound-debug.apk`. Nothing Android-related needs to be installed on your PC for this hosted build.

Package ID is `dev.chainflow.sealbound`, separate from Zodiac. ARM64, landscape, Internet access and the original bell icon are configured. Test scripts, evidence and Markdown docs are excluded from the game package. Version code increments with the workflow run number.

Optional signing secrets use exactly the same names and flow as Zodiac: ANDROID_KEYSTORE_BASE64, ANDROID_KEYSTORE_PASSWORD, ANDROID_KEY_ALIAS. Existing secrets in another repository are not automatically inherited or copied. Without them the action creates a temporary debug key; uninstall an older differently signed alpha before installing. With them it also builds `sealbound-release.apk`. The action never prints private keys or passwords, and no keystore is committed. Play Store AAB export and publishing are separate future steps.

In the separate Zodiac backend repository, the existing Server tests action also runs Sealbound's integration tests in a separate PostgreSQL database. Real phone touch/performance tests remain necessary even after the APK builds successfully.

## Verified build

The Android rules and APK jobs passed in https://github.com/lordace-coder/sealbound/actions/runs/46153862902 . Download `sealbound-android` from that run’s Artifacts section. ETC2/ASTC texture import is enabled in project settings and the Android preset. No release signing secrets were present, so this run produced the debug APK. Physical device verification remains outstanding.
