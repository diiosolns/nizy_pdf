# Test results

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
