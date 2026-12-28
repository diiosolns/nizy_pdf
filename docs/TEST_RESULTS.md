# Test results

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
