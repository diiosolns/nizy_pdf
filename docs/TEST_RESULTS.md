# Test results

## Phase 10, 28 December 2026

Run on Linux with Flutter 3.50.4, and on an Android 9 emulator without hardware acceleration or Google Play services.

**Passed**

- `dart format`: nothing to change. `flutter analyze`: no issues.
- `flutter test`: 317 tests, 13 more than in Phase 9. The new ones keep the store texts within the limits of the stores.
- Android code tests: 21.
- The App Bundle for Google Play builds and `bundletool validate` accepts it. It reports ID `com.diiosolns.nizypdf`, version 1.0.0 (1), minimum API 24 and target API 36, holds Google's test ad ID, and is signed with the upload key. A phone downloads about 16 MB of it (`bundletool get-size`).
- An APK made from that App Bundle, on the emulator: `tool/check_release_start.sh` accepts it, and Settings and Tools open.
- The release APK builds, 58.6 MB, signed with the upload key and aligned for 16 KB pages.
- The changed Xcode project can be read, and the new privacy file belongs to the app.

**Failed, then fixed**

- One App Bundle build, because Flutter tests ran in the same folder at the same time. See [BUILD_AND_DEPLOYMENT.md](BUILD_AND_DEPLOYMENT.md#store-pictures).

**Not run**

- The iOS archive. It needs macOS; GitHub builds it, without a signature, for the first time on the pull request.
- Anything that needs a store account: upload, Google's checks before release, TestFlight.
- A real phone, a real test ad, the consent form, and the app on an iPhone.
- The Kiswahili, including the store texts, has not been read by a fluent speaker.

## Phase 9, 28 December 2026

Run on Linux with Flutter 3.50.4, and for the first time on Android: an Android 9 emulator with a 720 x 1280 screen and 2 GB of memory. It has no hardware acceleration and no Google Play services. It shows whether things work. Its times are many times longer than a phone's and only serve to compare two versions.

**Passed**

- `dart format`: nothing to change. `flutter analyze`: no issues.
- `flutter test`: 304 tests, 2 more than in Phase 8, for reading a large part of a file in pieces and for a list that changes once when several files are missing.
- Android code tests: 21, this time with everything they need. One now also checks that Nizy PDF is left out of its own share sheet.
- `integration_test/app_test.dart` in profile mode on the emulator: the real app opens a 300-page file, scrolls, searches, marks a page, comes back to it and opens a second file.
- The release build on the emulator, by hand:
  - start, also after an update over the Phase 7 version, after a restart of the phone, in flight mode, and with the phone in Kiswahili
  - a file from Android's own picker, and from the Files app with Nizy PDF closed and running
  - a file sent without permission, a damaged file, and a file that is not a PDF: each is refused with its reason and is not listed
  - a locked file with a wrong and then the right password; its first page is not kept as a picture
  - 52 MB of photos on 30 pages, and 1,000 pages of text; a search that finds the only match on page 700
  - the last page after the app was stopped, turning the phone, Android's print preview, the share sheet
  - extracting two pages: the new file is there and the working folder is empty
  - Tools without a connection: no ad, no gap and no message
- `tool/check_release_start.sh` accepts the final build and rejects one without the fix below.
- The release APK builds, 58.6 MB with 64-bit and 32-bit ARM, 0.1 MB more than in Phase 8, and is signed like the earlier test apps.

**Measured**

| | Before | After |
|---|---|---|
| Size of all 1,000 pages known, file from another app, emulator, 2 runs each | 26.8 and 26.5 s | 17.5 and 16.9 s |
| The same on Linux, from a file descriptor, 2 runs each | 0.82 and 0.75 s | 0.22 and 0.21 s |

| | Result |
|---|---|
| Start on the emulator, median of 5 | 6.1 s, against 6.0 s for Phase 7, which has no ads package. That is within the spread of the runs. |
| Memory after the start (PSS) | 65 MB, against 59 MB for Phase 7 |
| Memory while scrolling 52 MB of photos | 121 to 199 MB, back to 121 MB afterwards |
| Memory in 1,000 pages of text | 83 MB, and 90 MB while searching |
| Reading 2,000 listed documents from the database, Linux | 19 to 28 ms after the first time |

The emulator drew every frame slower than 16 ms, as expected without a graphics chip. That says nothing about smoothness on a phone.

**Failed, then fixed**

- **The release build of Phase 8 stopped at its start.** The advertising SDK brings WorkManager 2.7, whose database class is created by name. The release build removed its constructor. The app tests, the debug build and GitHub's checks could not see it. `android/app/proguard-rules.pro` keeps it now, and GitHub starts the release build on every pull request.
- The first run on GitHub: its emulator did not start, because the tool that makes the phone and the emulator used different folders. The app was not reached. The workflow now names the folder and stops at once when the emulator does.
- Nizy PDF was listed in its own share sheet.
- Each missing file made Home read and draw its list again.

**Reviewed**

- Accessibility: every main screen has tests for touch size, labels, contrast and 200% text, in both languages and themes. On the emulator the labels reach Android's accessibility service, page text included.
- Privacy: after the runs the app's folder held only what [SECURITY.md](SECURITY.md) lists. The app's log lines contain numbers instead of file names.

**Not run**

- A real phone: smoothness, real start time, battery, printing on paper, WhatsApp and Telegram, a real screen reader.
- A real test ad and the consent form. The emulator has no Google Play services.
- Newer Android versions here. GitHub's new check starts the release build on Android 15.
- A full phone and withdrawn access on a device. Both are covered by app tests.
- The iOS app on an iPhone or simulator. GitHub compiles it on the pull request.
- The Kiswahili has not been read by a fluent speaker.

## Phase 8, 28 December 2026

Run on Linux with Flutter 3.50.4. In the app tests a stand-in takes the place of Google's SDK.

**Passed**

- `dart format`: nothing to change. `flutter analyze`: no issues.
- `flutter test`: 302 tests, 28 more than in Phase 7. The new ones cover:
  - consent before the SDK starts and before a request, and no request without it
  - one ad on Tools and on Favourites, none on Home, in Settings, in the reader or in a tool, and none left behind them
  - a file from another app, which opens without any ad work
  - an ad that arrives late and moves nothing, and its distance from buttons and cards
  - offline, no ad available, the app in the background, and a phone turned sideways
  - no consent form on top of an open sheet
  - Ad privacy choices shown only where required, and a message when they cannot load
  - an ad request that carries no extra data, and only Google's test IDs in the project
  - both tabs with an ad on a small phone at 200% text and on a tablet
- Android code tests: 21. They ran without Robolectric's native library, which could not be downloaded (HTTP 429). GitHub runs them with it.
- The release APK builds, 58.5 MB, 2.9 MB more than in Phase 7. It is aligned for 16 KB pages, asks for no user-facing permission, and is signed like the earlier test apps. It now has the internet and advertising ID permissions.

**Failed**

- None in the final run. On the way, the tests found an ad that stayed alive while the app was in the background, and a consent form that could open on top of a sheet. Both are fixed.

**Not run**

- A real test ad or the real consent form. Both need a phone.
- Anything else on a phone, including the start time with the new SDK.
- The iOS build with the advertising SDK. GitHub does that on the pull request.

## Phase 7, 28 December 2026

Run on Linux with Flutter 3.50.4.

**Passed**

- `dart format`: nothing to change. `flutter analyze`: no issues.
- `flutter test`: 274 tests, 32 more than in Phase 6. The new ones cover:
  - every text present in both languages with the same values, and none left in English
  - the language of the phone, a phone in a third language, a choice in the app, and the same after a restart
  - page numbers in Kiswahili for a screen reader
  - scrolling and zoom from Settings, for new files and for files with a choice of their own
  - files on page 1 with resuming off, and the old place kept
  - the screen kept on in the reader only, also when one file replaces another
  - thumbnails cleared and drawn again
  - history cleared: what is announced, and that favourites, files made by the tools and originals stay
  - rate, share and contact hidden without an address, and working with one
  - the privacy policy in the app and in the documents saying the same
  - Settings in both languages, and the other main screens in Kiswahili, on a small phone and in landscape at 200% text
- Android code tests: 21, 2 of them new, for keeping the screen on and sharing a text. This time they ran here with everything they need.
- The release APK builds, 55.6 MB with 64-bit and 32-bit ARM, 0.3 MB more than in Phase 6. It is aligned for 16 KB pages, has no permission to use the internet, asks for no user-facing permission, and is signed like the earlier test apps.

**Failed**

- None in the final run. On the way, the Kiswahili test found a match count that did not fit beside the search field on a small screen. It is fixed.

**Not run**

- Anything on a phone.
- The new iOS code has not been compiled yet. GitHub does that on the pull request.
- The Kiswahili has not been read by a fluent speaker.

## Phase 6, 28 December 2026

Run on Linux with Flutter 3.50.4.

**Passed**

- `dart format`: nothing to change. `flutter analyze`: no issues.
- `flutter test`: 242 tests, 79 more than in Phase 5. The tool tests make real files with the real PDF engine and open them again; only other apps, the pickers and saving to a folder are faked. They cover:
  - page order, text, links, outline and rotation after merge, split, extract, rotate and remove
  - originals unchanged, and pages that were left out really gone from the new file
  - two copies of one form, which keep their own answers
  - pictures in all eight camera directions, with their camera data removed, and each page size and orientation
  - three compression levels with the look compared, and a file that cannot get smaller
  - Stop at several moments, a full phone, a wrong result and an app closed in the middle: nothing is left behind
  - wrong ranges, removing every page, a locked file, a restricted file and a damaged file
  - files that were made: opened, shared, saved, renamed on a name clash, kept after a restart, and deleted
  - version 1, 2 and 3 databases moved to version 4 with their data
  - every tool screen on a small phone and in landscape at 200% text, on a tablet and in the dark theme, with touch size, labels and contrast
- New files were also read with two other PDF programs (qpdf through pikepdf, and Poppler), which reported no errors.
- The release APK builds, 55.3 MB with 64-bit and 32-bit ARM, 1.1 MB more than in Phase 5. It is aligned for 16 KB pages, asks for no user-facing permission, and is signed like the earlier test apps.
- Android code tests: 19, 4 of them new. Here they ran without Robolectric's native library, which could not be downloaded (HTTP 429). GitHub runs them with it.
- The iOS app compiles without signing on GitHub's macOS runner.
- Speed on Linux, which is **not** phone performance: compressing a 26.6 MB photo PDF took between 0.6 and 1.8 seconds.

**Failed**

- The first run on GitHub: 5 of the 19 Android code tests. Their shared helper did not accept an empty answer. The app's own code was right. The failure and the fix were both repeated here.

**Not run**

- Anything on a phone, including the photo picker, saving to a folder, and speed and memory with large files.

## Phase 5, 28 December 2026

Run on Linux with Flutter 3.50.4.

**Passed**

- `dart format`: nothing to change. `flutter analyze`: no issues.
- `flutter test`: 163 tests, 22 more than in Phase 4. The new ones cover:
  - a star added and removed on Home, Favourites and in the reader, also after a restart
  - Favourites sorted, and kept when the document leaves history
  - a bookmark added, named, opened after a restart, removed, and brought back with Undo
  - a bookmark on a page that a shorter file no longer has
  - a question before a removal that deletes bookmarks or the app's own copy
  - a missing file found as one already listed, which takes over star, page and bookmarks
  - copies with bookmarks kept when space is made
  - reading to the end when several wide pages are on screen together
  - version 1 and version 2 databases moved to version 3 with their data
  - the new screens at 200% text on a small phone and in landscape, Favourites on a tablet, and touch size, labels and contrast
- The release APK builds, 54.2 MB with 64-bit and 32-bit ARM. It is aligned for 16 KB pages, asks for no user-facing permission, and is signed like the Phase 3 and 4 test apps.
- The Phase 4 iOS code compiled on GitHub.

**Failed**

- None in the final run.

**Not run**

- Anything on a phone, including installing over the Phase 4 test app.
- Android code tests: a package they need could not be downloaded, because the server limited requests (HTTP 429). No Android code changed. GitHub runs them on the pull request.
- The iOS build of this phase, which GitHub also does on the pull request. No Swift code changed.

## Phase 4, 27 December 2026

Run on Linux with Flutter 3.50.4.

**Passed**

- `dart format`: nothing to change. `flutter analyze`: no issues.
- `flutter test`: 141 tests, 34 of them new. The reader tests use the whole app with the real PDF engine; other apps, the print screen and the browser are faked. They cover:
  - going to a page by slider, number, thumbnail and outline, and double-tap zoom
  - controls that hide while scrolling, return with a tap, and stay for a screen reader
  - page, scrolling, fit, rotation and low light after a restart
  - search in any case and across lines, next and previous, a word that is not there, and a scan
  - copying and printing, and a document that forbids both
  - links inside the document, to a website, and of a blocked kind
  - a locked document printed from an unlocked copy, which is gone afterwards
  - moving a version 1 database to version 2 with its data
  - small phone and landscape at 200% text, and touch size, labels and contrast in both themes
- Android code tests: 15, 5 of them new, for handing a file to the print screen.
- The release APK builds, 54.0 MB with 64-bit and 32-bit ARM. Its 64-bit libraries are aligned for 16 KB pages, it asks for no user-facing permission, and it is signed like the Phase 3 test app, so it installs over it.
- The iOS PDFium library that pdfrx uses contains no JavaScript engine.
- Reading speed on Linux, which is **not** phone performance: a 43 MB picture PDF opens in 68 ms or less, and 30 of its pages are drawn in 0.66 seconds. A 1,000-page text PDF opens in 6 ms or less.

**Failed**

- None in the final run.

**Not run**

- Anything on a phone, including real printing, smoothness, memory and a real screen reader.
- The iOS code of this phase has not been compiled yet. GitHub does that on the pull request.

## Phase 3, 27 December 2026

Run on Linux with Flutter 3.50.4.

**Passed**

- `dart format`: nothing to change. `flutter analyze`: no issues.
- `flutter test`: 107 tests. The new ones use a real database, real files and the real PDF engine; only other apps, the picker and the share sheet are faked. They cover:
  - opening through a file descriptor, streams, borrowed files after a restart, and files opened from another app with Nizy PDF closed or running
  - the same file opened twice, missing and found files, withdrawn permission, a full phone during copying
  - damaged, empty, non-PDF and locked files, with a wrong and a right password
  - sorting, search, the grid, rename, share, removing, and that the original is unchanged
  - every new screen at 200% text on a small phone and in landscape, with touch size and labels
- Android code tests: 10, on a simulated Android 16. They cover files from other apps, the picker, lasting access, copying, sharing and error codes.
- The iOS app compiles without signing on GitHub's macOS runner.
- The release APK builds for 64-bit and 32-bit ARM, 52.7 MB together. Its 64-bit libraries are aligned for 16 KB pages, and it asks for no user-facing permission.

**Failed**

- The first run on GitHub used Java 17, and Robolectric needs Java 21 for Android 16. The workflow now uses 21. The failure and the fix were both repeated here.

**Not run**

- Anything on a phone, including real pickers, WhatsApp, Telegram and email.
- Handing a file descriptor from Android to Dart. The simulated Android cannot do it. Each side is tested alone.
- The iOS app on an iPhone or simulator.
- Moving from an older database, because this is the first version.

## Phase 2, 27 December 2026

Run on Linux with Flutter 3.50.4.

**Passed**

- `dart format`: nothing to change. `flutter analyze`: no issues.
- `flutter test`: 50 tests. They cover tab order, Back, the theme choice after a restart, contrast in both themes, sizes and dates, row and tool actions, a small phone and landscape at 200% text, a tablet, touch size and screen reader labels.
- Android debug and release APKs build. The release APK reports ID `com.diiosolns.nizypdf`, version 0.1.0, minimum API 24 and target API 36, and asks for no user-facing permission. Its 64-bit ARM libraries are aligned for 16 KB pages.
- The release APK is 52.0 MB because it holds three processor types. A store download would hold one. It is signed with the debug key.
- The iOS launch screen file is well-formed.

**Failed**

- None in the final run.

**Not run**

- iOS build: it needs macOS and Xcode.
- App icon, themed icon, splash screen and app start on a phone or emulator. The workspace cannot run an emulator.

## Phase 1, 27 December 2026

There is no app code yet, so there are no app tests. These checks supported the technical choices.

**Passed**

- Flutter 3.50.4 installed; `flutter doctor` reports Flutter itself as healthy.
- The packages in the dependency review resolve together.
- PDF engine trial on Linux x64: 22 checks, all with the expected result. See the [dependency review](DEPENDENCY_AND_LICENSE_REVIEW.md#trial-results).
- Compression trial on three generated files.
- Android 64-bit PDFium libraries are aligned for 16 KB pages and built without JavaScript.

**Failed**

- `flutter doctor`: Android toolchain missing, because the workspace cannot download it. The Linux desktop toolchain is also incomplete, which this project does not need.

**Not run**

- Anything on Android or iOS, whether emulator or device.
- `flutter analyze` and `flutter test`: there is no project until Phase 2.
- Speed, memory and app size on a phone.
