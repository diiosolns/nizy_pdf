# Nizy PDF

A fast, offline PDF reader and toolkit for Android and iOS, built with Flutter. No account, no server, and no uploads: documents are opened and edited on the device.

**Status:** Phase 10 of 10 (release preparation), version 1.0.0, not published. The app opens PDFs, keeps a searchable list of recent files, and has a full reader with search, page thumbnails, low light, bookmarks and printing. Favourites have their own tab. Seven tools merge, split, extract, rotate, remove, compress and turn pictures into a PDF, all on the phone. Texts are in English and Kiswahili. Tools and Favourites have a place for one banner each, with Google's test ads only. See [development progress](docs/DEVELOPMENT_PROGRESS.md).

## Targets

| | Value |
|---|---|
| Flutter / Dart | 3.50.4 / 3.14.4 (stable, 21 December 2026) |
| Android | minimum API 24, target API 36, application ID `com.diiosolns.nizypdf` (proposed) |
| iOS | minimum 15.0, bundle ID `com.diiosolns.nizypdf` (proposed) |

## Run it

```
flutter pub get
flutter run
```

Tests: `flutter analyze` and `flutter test`. See [build and deployment](docs/BUILD_AND_DEPLOYMENT.md) for setup, identifiers, icons and screenshots.

## Documentation

- [Requirements](docs/SOFTWARE_REQUIREMENTS_SPECIFICATION.md)
- [Architecture](docs/SYSTEM_ARCHITECTURE.md)
- [Database](docs/DATABASE_DESIGN.md)
- [Screens and design](docs/UI_UX_DESIGN.md)
- [Dependencies and licences](docs/DEPENDENCY_AND_LICENSE_REVIEW.md)
- [Roadmap and risks](docs/DEVELOPMENT_ROADMAP.md)
- [Build and deployment](docs/BUILD_AND_DEPLOYMENT.md)
- [How PDF processing works](docs/PDF_PROCESSING_GUIDE.md)
- [Security](docs/SECURITY.md)
- [Advertising and consent](docs/ADMOB_INTEGRATION.md)
- [Google Play submission](docs/GOOGLE_PLAY_SUBMISSION.md)
- [App Store submission](docs/APP_STORE_SUBMISSION.md)
- [Privacy policy](docs/PRIVACY_POLICY.md)
- [User guide](docs/USER_GUIDE.md)
- [Test plan](docs/TEST_PLAN.md)
- [Test results](docs/TEST_RESULTS.md)
- [Progress and next step](docs/DEVELOPMENT_PROGRESS.md)

## Branches

`main` holds releases, `develop` is for integration, and each phase has one `feature/*` branch. Changes reach `develop` and `main` by pull request only. Commits follow [Conventional Commits](https://www.conventionalcommits.org/).
