# Development progress

**Current phase:** 8, `feature/admob-integration`
**State:** built for Android and tested on Linux, waiting for the owner's review.

## Last completed work

Google's test ads on Tools and Favourites, consent before the first request, Ad privacy choices in Settings, and the advertising part of the privacy policy. One package was added, `google_mobile_ads`. See [ADMOB_INTEGRATION.md](ADMOB_INTEGRATION.md).

## Outstanding

- Real ads wait for the owner's AdMob IDs, a consent message written in AdMob, and approval.
- No real test ad and no real consent form has been seen yet. That needs a phone.
- The Kiswahili texts need a review by a fluent speaker.
- The owner has to choose a contact address and a web address for the privacy policy. Until then Settings hides Contact developer, and the policy names no contact. Rate and Share appear once the store addresses exist. All of them go into `lib/app/app_links.dart`.
- The system's own screens, such as the file picker, follow the phone's language and not the choice in the app.
- Nothing has been tried on a phone yet, including Phases 3 to 7. The checklists are in [TEST_PLAN.md](TEST_PLAN.md#phone-checklist-for-phase-3).
- Tools: pictures in CMYK, with a colour table, in JPEG 2000 or in fax formats are not compressed. The page tools drop accessibility tags and page labels.
- A tool stops when the app is closed, or when another app opens a file in Nizy PDF. If Android closes the app while photos are being picked, they have to be picked again.
- Speed and memory on a phone are not measured, so the limits for page images are pdfrx's own.
- Reopening returns to the page, not to the exact place on it.
- Low light reverses light and dark, so a dark coloured heading becomes a light one.
- A screen reader reads the words of a link in a PDF, but the link button itself has no name. That is a gap in pdfrx.
- On iOS an original cannot be renamed, only copies inside the app.
- The proposed IDs `com.diiosolns.nizypdf` have not been checked against existing store registrations.

## Decisions by the owner

- 27 December 2026: layouts approved, PR 1 merged, repository stays public. Later the same day, PR 3 merged.
- 28 December 2026: Phases 4 to 6 merged.

## Next step

Phase 9 on `feature/testing-optimization`, branched from `develop` after this phase is merged:

1. Integration tests, and the full test matrix on the phones that are available.
2. Speed, memory and size measured on a phone, also with the advertising SDK.
3. A review of accessibility and privacy, and fixes for what the checklists find.
