# Development progress

**Current phase:** 9, `feature/testing-optimization`
**State:** built for Android, tested on Linux and on an Android 9 emulator, waiting for the owner's review.

## Last completed work

The app ran on Android for the first time, on an emulator. That showed that the release build of Phase 8 stopped at its start, which is fixed and now checked on GitHub. Long files from other apps are ready sooner. A test drives the real app on a phone or emulator. No package was added to the app. See [TEST_RESULTS.md](TEST_RESULTS.md).

## Outstanding

- Real ads wait for the owner's iOS IDs, a European consent message, which the owner will write in AdMob at the end, and approval. The message has to be there before real ads are switched on.
- No real test ad and no real consent form has been seen yet. That needs a phone.
- The Kiswahili texts need a review by a fluent speaker.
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
- The proposed IDs `com.diiosolns.nizypdf` have not been checked against existing store registrations.

## Decisions by the owner

- 27 December 2026: layouts approved, PR 1 merged, repository stays public. Later the same day, PR 3 merged.
- 28 December 2026: Phases 4 to 8 merged. The European consent message is written at the end.

## Next step

Phase 10 on `feature/release-preparation`, branched from `develop` after this phase is merged:

1. Signing for the stores, the Android App Bundle and the iOS configuration.
2. Store texts, screenshots, privacy disclosures and submission guides.
3. The consent message in AdMob, then real ads after the owner's approval.
