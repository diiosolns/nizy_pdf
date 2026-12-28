# Build and deployment

Release signing, store builds and submission are added in Phase 10.

## Tools

- Flutter 3.50.4 (stable)
- Android: Android SDK 36 and Java 17 or later. The Android code tests need Java 21.
- iOS: macOS with Xcode 26 or later

## Commands

| Task | Command |
|---|---|
| Install packages and generate the language files | `flutter pub get` |
| Run on a connected phone | `flutter run` |
| Check code | `dart format .`, `flutter analyze`, `flutter test` |
| Android test build | `flutter build apk --debug` |
| Android code tests, after a test build | `cd android && ./gradlew :app:testDebugUnitTest` |
| Test the real app on a phone or emulator, with measurements | `flutter drive --profile --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart` |
| Check that the finished Android app starts on a phone or emulator | `flutter build apk --release`, then `sh tool/check_release_start.sh` |
| Regenerate database code after changing a table | `dart run build_runner build` |
| iOS compile check, without signing | `flutter build ios --debug --no-codesign` |

## Identifiers

Both are `com.diiosolns.nizypdf`, which is a proposal until the app is registered. Each is set in one place:

- Android: `nizy.applicationId` in `android/gradle.properties`
- iOS: `NIZY_BUNDLE_ID` in `ios/Flutter/App.xcconfig` (the unit test target has its own ID in the Xcode project)

The version is `version` in `pubspec.yaml`. The minimum versions are Android 7.0 (API 24) and iOS 15.0.

## Advertising IDs

The AdMob app ID is `nizy.admobAppId` in `android/gradle.properties` and `NIZY_ADMOB_APP_ID` in `ios/Flutter/App.xcconfig`. The banner units are in `lib/data/ads/ad_config.dart`. All are Google's test IDs; see [how to change them](ADMOB_INTEGRATION.md#switching-to-real-ads).

## Contact and store addresses

`lib/app/app_links.dart` holds the contact address and the two store pages. Settings hides the action of every address that is empty.

## Texts

`lib/l10n/app_en.arb` is the template and `app_sw.arb` the Kiswahili. `flutter pub get` turns them into code. A text that is missing in one language, or lost one of its values, fails `test/l10n/translations_test.dart`. After changing the privacy texts, change [PRIVACY_POLICY.md](PRIVACY_POLICY.md) too; the same test compares them.

A new language needs its ARB file, a name in `LanguagePreference`, a row in Settings and an entry under `CFBundleLocalizations` in `ios/Runner/Info.plist`.

## Branding

`branding/logo.svg` is the source drawing. After changing it, update the same shape in `tool/generate_icons.py`, `lib/core/widgets/nizy_logo.dart` and the three vector files in `android/app/src/main/res/drawable`, then run `python3 tool/generate_icons.py` (needs Pillow). It writes the older Android icons, all iOS icons, the iOS launch image and the 512-pixel store icon.

## Design screenshots

`python3 tool/screenshots/example_files.py` (needs reportlab and Pillow), then `flutter test tool/screenshots/screenshots_test.dart`. They write to `docs/design/phase-8`.

## Checks on GitHub

`.github/workflows/checks.yml` runs on pull requests into `develop` and `main`: format, analyzer and tests on Linux, a start of the finished Android app on an emulator, and an unsigned iOS build on macOS.

## The finished Android app is not the tested one

A release build leaves out Java code that seems unused. Code that is only called by name is then missing, and no app test sees it. The Phase 8 build stopped at its start for this reason. Rules for what must stay are in `android/app/proguard-rules.pro`. Start a release build after every change of a package that has Android code.

## Signing

Release builds use the debug key for now and must not be published. Keys and `key.properties` never go into the repository; `.gitignore` excludes them.
