# Test results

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
