# Development progress

**Current phase:** 6, `feature/pdf-tools`
**State:** built for Android and tested on Linux, waiting for the owner's review.

## Last completed work

Seven offline tools: merge, split, extract, rotate, remove pages, images to PDF and compress. New files are kept under Files you made. Compression uses the app's own code, so no extra engine was added.

## Outstanding

- Nothing has been tried on a phone yet, including Phases 3 to 5. The checklists are in [TEST_PLAN.md](TEST_PLAN.md#phone-checklist-for-phase-3).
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

## Next step

Phase 7 on `feature/settings-localization`, branched from `develop` after this phase is merged:

1. Fix what the phone checklists find.
2. The remaining settings, and what they change in the reader.
3. Kiswahili for every text, then a review by a fluent speaker.
