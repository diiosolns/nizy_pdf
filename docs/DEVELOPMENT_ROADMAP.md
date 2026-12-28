# Roadmap and risks

Each phase ends with updated documents, a report and the owner's approval before any push. Merges need separate approval.

| Phase | Branch | Done when |
|---|---|---|
| 1 | `feature/project-setup` | Requirements, architecture, database, layouts and dependencies are reviewed |
| 2 | `feature/ui-design-system` | App starts on both themes with four tabs, logo, icons, splash and shared components; analyzer and widget tests pass |
| 3 | `feature/file-management` | Pick, open from other apps, recents, thumbnails, search and sort work after restart; migration tests are in place |
| 4 | `feature/pdf-reader` | Reader requirements pass on the test files; first real-device measurements are recorded |
| 5 | `feature/favourites-bookmarks` | Favourites, bookmarks, progress and resume survive restart |
| 6 | `feature/pdf-tools` | Every tool's output is checked for page order and rotation, and originals stay byte-for-byte the same; compression decided |
| 7 | `feature/settings-localization` | All text in English and Kiswahili, checked by a fluent speaker; no dead controls |
| 8 | `feature/admob-integration` | Test ads and consent work; tests prove the reader and Settings are ad-free |
| 9 | `feature/testing-optimization` | Full test matrix run on available devices; defects fixed; accessibility and privacy reviewed |
| 10 | `feature/release-preparation` | Signed builds where credentials exist, store text, screenshots, disclosures and submission steps |

## Documents still to write

| Phase | Document |
|---|---|
| 2 | BUILD_AND_DEPLOYMENT, TEST_PLAN |
| 3 | SECURITY |
| 6 | PDF_PROCESSING_GUIDE |
| 7 | PRIVACY_POLICY, USER_GUIDE |
| 10 | GOOGLE_PLAY_SUBMISSION, APP_STORE_SUBMISSION |

## Risks

| Risk | Effect | Plan |
|---|---|---|
| The cloud workspace can build for Android but cannot run an emulator | Nothing is seen running before it reaches a phone | The owner installs a test APK after each phase |
| No macOS, iPhone or Apple account available yet | iOS code can be written but not verified | The `Checks` workflow compiles it on GitHub's macOS runner; a real iPhone for Phase 9 |
| No low-end Android phone available yet | Speed and memory claims cannot be made | Needed from Phase 4 |
| Files from messaging apps give temporary access only | Recents would break | Private copy after the first page appears (built in Phase 3) |
| Reading straight from an Android content URI works on Linux but is untried on a phone | More copying and slower first open | Try with the Phase 3 test APK; fall back to private copies |
| `material_ui` is new, and some packages may still use the old library | Mismatched or broken widgets | Use packages without their own widgets where possible; test screens in debug mode |
| Compression adds about 11 MB or more before store compression | Larger download on low-end phones | Solved in Phase 6: the app's own code compresses, without another engine |
| The app writes PDFs with its own code | An unusual file could come out wrong | Every result is reopened and checked before it is saved, and originals are never changed |
| Printing may load the whole file into memory | Failure on very large files | Solved in Phase 4: the file goes straight to the system's print screen |
| Banner near navigation breaks AdMob guidance | Ads limited or account at risk | Solved in Phase 8: banner under the page title, away from buttons |

## Store rules that affect the plan

- Google Play: new apps must target [API 36](https://support.google.com/googleplay/android-developer/answer/11926878) (since 31 August 2026) and support [16 KB pages](https://developer.android.com/16kb-page-size).
- App Store: uploads must be [built with Xcode 26 or later and the iOS 26 SDK](https://developer.apple.com/support/upcoming-requirements/) (since 28 April 2026), and include approved reasons for listed APIs.
- AdMob: a [Google-certified consent platform](https://developers.google.com/admob/flutter/privacy/gdpr) is required for users in the EEA and UK. Google's own consent SDK meets this.

Checked again in Phase 10, on 28 December 2026: no change.

## Needed from the owner

| When | What |
|---|---|
| Phase 2 | Approval of the layouts (done); a first start on an Android phone |
| Phase 4 | A low-end Android phone to measure on |
| Phase 7 | Kiswahili review, developer contact address, a web address for the privacy policy |
| Phase 8 | AdMob app and ad unit IDs, then approval to activate |
| Phase 10 | Google Play and Apple developer accounts, signing keys, final application IDs |
