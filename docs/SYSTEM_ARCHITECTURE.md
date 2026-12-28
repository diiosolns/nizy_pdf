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
  core/         formats, document menu, shared widgets
  data/
    database/   Drift tables, DAOs, migrations
    documents/  document repository, access channel, sorting and search
    pdf/        PDF engine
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

### One place for the PDF engine

`PdfEngine` in `lib/data/pdf` opens documents and draws thumbnails; Phase 6 adds assembling and saving. The reader widget uses pdfrx directly, because wrapping a viewer widget adds cost with no benefit. Tools use only `PdfEngine`, so the compression engine can be added or replaced without changing screens.

PDFium handles one call at a time within the process, and pdfrx runs it off the UI thread. Heavy tool work therefore queues behind page rendering. The app runs one tool job at a time.

### Our own document access channel

General picker packages do not give us both persistent access and "open with" handling, so a small channel in Kotlin and Swift does this:

| Need | Android | iOS |
|---|---|---|
| Pick | `ACTION_OPEN_DOCUMENT` | `UIDocumentPickerViewController`, opened in place |
| Keep access | `takePersistableUriPermission` | security-scoped bookmark stored in the database |
| Open from other apps | `ACTION_VIEW` and `ACTION_SEND` for `application/pdf` | document types with open in place, scene URL callbacks |
| Read | file descriptor from `ContentResolver` | coordinated read inside start/stop security scope |
| Rename | `DocumentsContract.renameDocument` when the provider's flags allow it | not possible for a single picked file; copies inside the app can be renamed |
| Share | the original, lent to the chosen app | share sheet |
| Print | `PrintManager`, fed from the file piece by piece | `UIPrintInteractionController` with the file's address |

No storage permission is needed on either platform. The code is in `DocumentAccess.kt`, `DocumentAccess.swift` and `lib/data/documents/document_access.dart`.

On Android the activity is `singleTask`, so a file from another app reaches the running app instead of starting a second one on the same database. Flutter's own deep linking is off on both platforms, because it would treat the file address as a page of the app.

### Opening a document

1. The picker, a list or another app leads to the reader route at once. The reader does the rest.
2. `DocumentRepository.resolve` finds the existing entry or adds one that stays hidden until the file has opened.
3. Android hands Dart a file descriptor, and PDFium reads from it with `pread`. Nothing is copied. A stream that cannot seek, as from some cloud providers, is copied into the app first.
4. If a password is required, the reader asks. The password stays in memory only while the document is open.
5. After the first page appears, a borrowed file is copied into the app, because messaging apps take their permission back. Then the thumbnail is drawn.

The descriptor route is tested on Linux with the real engine, and still has to be tried on a phone. PDFium asks for data on Dart's main thread. On Linux that made no difference to opening or drawing: 30 pages of a 43 MB picture PDF took 0.66 seconds both ways. A phone may differ.

### The reader

`ReaderController` owns the open document, the page and the view. `ReaderView` holds the pdfrx viewer and the bars. The bars lie over the pages, so the page does not jump when they hide; the viewer has a margin of the same size, so the first and last lines can be pulled out from under them.

- **View:** scrolling, fit and rotation are kept for each document, low light for the whole app. Rotation changes only the pages in memory, never the file, and is left out of a printed copy.
- **Low light** turns light colours dark and leaves pictures alone. When the nearby pages have no text the document is treated as a scan, and pictures are darkened too.
- **Search** starts at the current page, ignores case, matches across line ends, and stops at 1,000 matches.
- **Bookmarks** come from `BookmarkRepository`. The button and the list watch the same query, so they always agree.
- **Links and outline** keep the current zoom instead of the one in the file.

Back from a file that another app opened goes to Home, where the document is now on top.

### Tools

Each job writes to a temporary file in private storage, reopens it to check that it is valid and has the expected page count, then moves it to its final name. Failure or cancelling deletes the temporary file, and startup removes leftovers. Before starting, the app compares free space with the estimated output size.

Tools that rearrange pages are refused when the document's permissions forbid assembly. Building a new file from a locked PDF would otherwise silently drop its protection.

### Navigation

GoRouter with four stateful branches (Home, Favourites, Tools, Settings). The reader and tool flows are top-level routes above the tabs, so no tab bar or ad can appear in them.

### Advertising

One `AdService` owns consent, initialisation and the banner. It starts after the first frame and only when a tab screen that allows ads is visible. The reader feature may not import it, and a test will check that.

## Errors

Repositories throw a `DocumentFailure` with one of `notFound`, `accessLost`, `corrupt`, `unsupported`, `lowStorage`, `cannotPrint` or `unknown`. Each has one message per language. A password is asked for again until it is right or the user leaves.

## Security

See also [SECURITY.md](SECURITY.md).

- The Android and iOS engine builds are made without a JavaScript engine, so scripts inside a PDF cannot run. Both were checked, see [SECURITY.md](SECURITY.md#documents).
- External links show the full address and ask before opening. Only `http`, `https`, `mailto` and `tel` are allowed.
- Logs never contain names, paths, text or passwords.
- Private copies are excluded from Android backup and iCloud backup, and iOS file protection stays on.

## Performance

Thumbnails (300) and private copies (500 MB) have limits, and the documents opened longest ago lose theirs first. Page images have pdfrx's default limit. These are adjusted once there are measurements from a phone.
