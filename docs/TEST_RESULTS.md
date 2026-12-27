# Test results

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
