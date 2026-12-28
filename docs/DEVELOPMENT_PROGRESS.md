# Development progress

**Current phase:** 10, `feature/release-preparation`
**State:** ready for a test track of Google Play. Not published. Waiting for the owner's review.

## Last completed work

Release builds can be signed with an upload key, which is kept outside this repository. The version is 1.0.0. The iOS project has its privacy file and export settings, and GitHub now builds a release archive without a signature. Store texts, pictures, proposed privacy answers and submission guides are written. No package was added. See [TEST_RESULTS.md](TEST_RESULTS.md).

## Outstanding

- Real ads wait for the European consent message, which the owner will write in AdMob at the end, and for approval. All four IDs are known. The message has to be there before real ads are switched on.
- No real test ad and no real consent form has been seen yet. That needs a phone.
- The Kiswahili texts, now including the store page, need a review by a fluent speaker.
- The owner has to choose a contact address and a web address for the privacy policy. Until then Settings hides Contact developer, and the policy names no contact. Rate and Share appear once the store addresses exist. All of them go into `lib/app/app_links.dart`.
- The system's own screens, such as the file picker, follow the phone's language and not the choice in the app.
- Nothing has been tried on a real phone yet. The checklists are in [TEST_PLAN.md](TEST_PLAN.md#phone-checklist-for-phase-3).
- Tools: pictures in CMYK, with a colour table, in JPEG 2000 or in fax formats are not compressed. The page tools drop accessibility tags and page labels.
- A tool stops when the app is closed, or when another app opens a file in Nizy PDF. If Android closes the app while photos are being picked, they have to be picked again.
- Speed on a real phone is not measured. Memory stayed below 200 MB on the emulator, so the limits for page images are still pdfrx's own.
- Reopening returns to the page, not to the exact place on it.
- Low light reverses light and dark, so a dark coloured heading becomes a light one.
- A screen reader reads the words of a link in a PDF, but the link button itself has no name. That is a gap in pdfrx.
- On iOS an original cannot be renamed, only copies inside the app.
- Before the iPhone version: a Mac, an Apple account, and decisions on tracking and encryption. See [APP_STORE_SUBMISSION.md](APP_STORE_SUBMISSION.md#decide-first).
- App Store screenshots are drafts until they can be taken on Apple devices.
- The proposed IDs `com.diiosolns.nizypdf` have not been checked against existing store registrations.

## Decisions by the owner

- 27 December 2026: layouts approved, PR 1 merged, repository stays public. Later the same day, PR 3 merged.
- 28 December 2026: Phases 4 to 8 merged. The European consent message is written at the end.

## Next step

1. The owner chooses a contact email. It goes into `lib/app/app_links.dart` and the privacy policy, and the App Bundle is built again.
2. The owner opens a Google Play account and uploads the App Bundle to internal testing, as in [GOOGLE_PLAY_SUBMISSION.md](GOOGLE_PLAY_SUBMISSION.md#order-of-work).
3. The consent message in AdMob, then real ads after the owner's approval, in a new build.
4. `develop` into `main` by pull request, after the owner's approval.
