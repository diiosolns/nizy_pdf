# System architecture

## Overview

One Flutter app with feature folders and thin layers. Screens talk to Riverpod controllers, controllers talk to repositories, and only repositories know about Drift, files or platform channels.

```
Screen  ->  Controller (Riverpod)  ->  Repository  ->  Drift / files / PDF engine / platform channel
```

## Folder structure

```
lib/
  main.dart
  app/          app widget, router, theme, startup
  core/         errors, file sizes, logging, shared widgets
  data/
    database/   Drift tables, DAOs, migrations
    documents/  document repository, access channel, thumbnails
    pdf/        PDF engine interface and its pdfrx implementation
    settings/   SharedPreferences repository
  features/
    home/  reader/  favourites/  tools/  settings/  ads/
  l10n/         app_en.arb, app_sw.arb
android/  ios/
test/  integration_test/
```

A feature may use `core` and `data`. It may not import another feature, except through the router.

## Main decisions

### Material as a package

Flutter 3.50 deprecates `package:flutter/material.dart` in favour of the separate `material_ui` and `cupertino_ui` packages ([migration guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui)). The two sets of widgets are different types and do not share themes. The app starts on `material_ui`, which pdfrx 3.9 also uses. CI should fail on any import of the old library in `lib/`.

### PDF engine behind an interface

`PdfEngine` covers open, page info, render thumbnail, assemble and save. The reader widget uses pdfrx directly, because wrapping a viewer widget adds cost with no benefit. Tools use only the interface, so the compression engine can be added or replaced without changing screens.

PDFium handles one call at a time within the process, and pdfrx runs it off the UI thread. Heavy tool work therefore queues behind page rendering. The app runs one tool job at a time.

### Our own document access channel

General picker packages do not give us both persistent access and "open with" handling, so a small channel in Kotlin and Swift does this:

| Need | Android | iOS |
|---|---|---|
| Pick | `ACTION_OPEN_DOCUMENT` | `UIDocumentPickerViewController`, opened in place |
| Keep access | `takePersistableUriPermission` | security-scoped bookmark stored in the database |
| Open from other apps | `ACTION_VIEW` and `ACTION_SEND` for `application/pdf` | document types with open in place, scene URL callbacks |
| Read | file descriptor from `ContentResolver` | coordinated read inside start/stop security scope |
| Rename | `DocumentsContract.renameDocument` when the provider's flags allow it | file coordinator, when permitted |

No storage permission is needed on either platform.

### Opening a document

1. Record the request (cold start, warm start or picker) and go to the reader route at once.
2. If the descriptor supports seeking, read from it directly. If not, copy to private storage first and show progress.
3. If a password is required, show the prompt. The password stays in memory only while the document is open.
4. Show the page, then save metadata and the thumbnail in the background.
5. If access is temporary, as with most messaging apps, make a private copy after the first page appears, so that Recents still works later.

Files are matched first by source URI, then by size and SHA-256 fingerprint. A repeat open reuses the entry and any private copy. Reading directly from a descriptor through pdfrx's `openCustom` callback is planned but not yet tested on a device; the fallback is a private copy.

### Tools

Each job writes to a temporary file in private storage, reopens it to check that it is valid and has the expected page count, then moves it to its final name. Failure or cancelling deletes the temporary file, and startup removes leftovers. Before starting, the app compares free space with the estimated output size.

Tools that rearrange pages are refused when the document's permissions forbid assembly. Building a new file from a locked PDF would otherwise silently drop its protection.

### Navigation

GoRouter with four stateful branches (Home, Favourites, Tools, Settings). The reader and tool flows are top-level routes above the tabs, so no tab bar or ad can appear in them.

### Advertising

One `AdService` owns consent, initialisation and the banner. It starts after the first frame and only when a tab screen that allows ads is visible. The reader feature may not import it, and a test will check that.

## Errors

Repositories return typed failures: `needsPassword`, `wrongPassword`, `corrupt`, `notFound`, `accessLost`, `unsupported`, `lowStorage`, `cancelled`. Each has one message per language and one recovery action. pdfrx reports a missing password and a wrong password with the same exception, so the app tells them apart by whether an attempt was made.

## Security

- The Android and iOS engine builds are made without a JavaScript engine, so scripts inside a PDF cannot run. The Android build settings were checked (`pdf_enable_v8 = false`); the iOS build is still to be checked in Phase 4.
- External links show the full address and ask before opening. Only `http`, `https`, `mailto` and `tel` are allowed.
- Logs never contain names, paths, text or passwords.
- Private copies are excluded from Android backup and iCloud backup, and iOS file protection stays on.

## Performance

Page images, thumbnails and private copies each have a size limit with least-recently-used removal. Limits are set from device measurements in Phase 4.
