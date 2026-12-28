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
  core/         formats, document menu, ad place, shared widgets
  data/
    database/   Drift tables, DAOs, migrations
    documents/  document repository, access channel, sorting and search
    pdf/        PDF engine
    pdf/tools/  reading and writing PDF objects, page assembly, compression
    device/     screen and share sheet channel
    ads/        consent, advertising SDK
    settings/   SharedPreferences repository
    tools/      runs tool jobs
  features/
    home/  reader/  favourites/  tools/  settings/
  l10n/         app_en.arb, app_sw.arb
android/  ios/
test/  integration_test/
```

A feature may use `core` and `data`. It may not import another feature, except through the router.

## Main decisions

### Material as a package

Flutter 3.50 deprecates `package:flutter/material.dart` in favour of the separate `material_ui` and `cupertino_ui` packages ([migration guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui)). The two sets of widgets are different types and do not share themes. The app starts on `material_ui`, which pdfrx 3.9 also uses. CI should fail on any import of the old library in `lib/`.

### One place for the PDF engine

`PdfEngine` in `lib/data/pdf` opens documents, draws thumbnails and writes unlocked, repaired copies. The code in `lib/data/pdf/tools` builds new files from those. The reader widget uses pdfrx directly, because wrapping a viewer widget adds cost with no benefit. The tool screens know only `ToolRunner`, so the code behind a tool can be replaced without changing them.

PDFium handles one call at a time within the process, and pdfrx runs it off the UI thread. Heavy tool work therefore queues behind page rendering. The app runs one tool job at a time.

### Our own document access channel

General picker packages do not give us both persistent access and "open with" handling, so a small channel in Kotlin and Swift does this:

| Need | Android | iOS |
|---|---|---|
| Pick one or many | `ACTION_OPEN_DOCUMENT` | `UIDocumentPickerViewController`, opened in place |
| Save to the phone | `ACTION_CREATE_DOCUMENT` | `UIDocumentPickerViewController` for exporting |
| Free space | `File.usableSpace` | volume capacity for important usage |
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
3. Android hands Dart a file descriptor. A file of up to 16 MB is read into memory; from a larger one PDFium reads what it needs with `pread`. Nothing is copied to storage. A stream that cannot seek, as from some cloud providers, is copied into the app first.
4. If a password is required, the reader asks. The password stays in memory only while the document is open.
5. After the first page appears, a borrowed file is copied into the app, because messaging apps take their permission back. Then the thumbnail is drawn.

The descriptor route works with the real engine on Linux and on an Android 9 emulator. PDFium asks for data on Dart's main thread, and each request takes a round trip. A long text document makes thousands of small ones: with 1,000 pages, reading all page sizes took 0.75 to 0.82 seconds on Linux, against 0.21 from memory. That is why files up to 16 MB are kept in memory while they are open. A large file of pictures makes few, large requests and gains nothing.

### The reader

`ReaderController` owns the open document, the page and the view. `ReaderView` holds the pdfrx viewer and the bars. The bars lie over the pages, so the page does not jump when they hide; the viewer has a margin of the same size, so the first and last lines can be pulled out from under them.

- **View:** scrolling and fit come from the settings, except where the user chose something else for a document. Rotation is kept for each document, low light for the whole app. Rotation changes only the pages in memory, never the file, and is left out of a printed copy.
- **Low light** turns light colours dark and leaves pictures alone. When the nearby pages have no text the document is treated as a scan, and pictures are darkened too.
- **Search** starts at the current page, ignores case, matches across line ends, and stops at 1,000 matches.
- **Bookmarks** come from `BookmarkRepository`. The button and the list watch the same query, so they always agree.
- **Links and outline** keep the current zoom instead of the one in the file.

Back from a file that another app opened goes to Home, where the document is now on top.

### Settings and language

Each setting is one line in `settings_repository.dart`: a provider with a way to read it and to write it. Preferences are read before the first frame, so the app never starts in the wrong language or theme.

`NizyApp` passes the chosen language to Flutter, or nothing when the app should follow the phone. A phone in another language gets English. `PdfTexts` gives the PDF viewer the app's words, so a screen reader hears page numbers in the same language.

Keeping the screen on goes through a second small channel, `nizy_pdf/device`. All open readers share one provider for it, which ends when the last one closes.

Clearing the history deletes only entries that are in no other list. Favourites and files made by the tools stay with everything about them.

### Tools

`ToolScreen` leads from choosing files to the result, and one setup widget per tool turns the choices into a `ToolJob`. `ToolRunner` carries it out: it checks the free space, writes to `library/working`, reopens the result, counts the pages, draws the first one, and only then moves the file into `library/copies`. A job with several files keeps all of them or none. Failure or Stop deletes the working files, and so does the next start.

Reading and writing happen in a separate isolate, so the screen stays smooth. Only the phone's picture decoder is called from the main one. The [processing guide](PDF_PROCESSING_GUIDE.md) explains the files themselves.

Tools are refused when the author forbids copying, printing or rearranging. The new file has no protection, so it would lift those limits. A file that only has a password can be used after entering it, and the screen says that the new file has none.

### Navigation

GoRouter with four stateful branches (Home, Favourites, Tools, Settings). The reader and tool flows are top-level routes above the tabs, so no tab bar or ad can appear in them.

### Advertising

One `AdService` owns consent, initialisation and the banner. It starts after the first frame and only when a tab screen that allows ads is visible. `AdSlot` in `lib/core/ads` is its place on a screen. Only Tools and Favourites may import it, and a test checks that. See [ADMOB_INTEGRATION.md](ADMOB_INTEGRATION.md).

## Errors

Repositories throw a `DocumentFailure` with one of `notFound`, `accessLost`, `corrupt`, `unsupported`, `lowStorage`, `cannotPrint` or `unknown`. Each has one message per language. A password is asked for again until it is right or the user leaves.

## Security

See also [SECURITY.md](SECURITY.md).

- The Android and iOS engine builds are made without a JavaScript engine, so scripts inside a PDF cannot run. Both were checked, see [SECURITY.md](SECURITY.md#documents).
- External links show the full address and ask before opening. Only `http`, `https`, `mailto` and `tel` are allowed.
- Logs never contain names, paths, text or passwords.
- Private copies are excluded from Android backup and iCloud backup, and iOS file protection stays on.

## Performance

Thumbnails (300) and private copies (500 MB) have limits, and the documents opened longest ago lose theirs first. Page images have pdfrx's default limit of 100 MB; see the measured memory in [TEST_RESULTS.md](TEST_RESULTS.md). The missing-file check on Home writes all its results at once, so the lists are drawn again only once.
