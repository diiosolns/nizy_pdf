# Development progress

**Current phase:** 4, `feature/pdf-reader`
**State:** built for Android and tested on Linux, waiting for the owner's review.

## Last completed work

The full reader: hiding controls, page slider, jump to page, thumbnails, outline, horizontal scrolling, fit and rotation remembered per document, low light, text selection, search, links, sharing and printing.

## Outstanding

- Nothing has been tried on a phone yet, including Phase 3. The checklists are in [TEST_PLAN.md](TEST_PLAN.md#phone-checklist-for-phase-3).
- Speed and memory on a phone are not measured, so the limits for page images are pdfrx's own.
- The Phase 4 iOS code, which adds printing, has not been compiled. GitHub does that on the pull request.
- Low light reverses light and dark, so a dark coloured heading becomes a light one.
- A screen reader reads the words of a link in a PDF, but the link button itself has no name. That is a gap in pdfrx.
- On iOS an original cannot be renamed, only copies inside the app.
- The proposed IDs `com.diiosolns.nizypdf` have not been checked against existing store registrations.

## Decisions by the owner

- 27 December 2026: layouts approved, PR 1 merged, repository stays public. Later the same day, PR 3 merged.

## Next step

Phase 5 on `feature/favourites-bookmarks`, branched from `develop`:

1. Fix what the phone checklists and the iOS build find.
2. Bookmarks: a table (database version 3), a button in the reader's bottom bar, and a third tab beside Pages and Outline.
3. Favourites, and reading progress.
