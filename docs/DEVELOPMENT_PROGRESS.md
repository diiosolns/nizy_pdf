# Development progress

**Current phase:** 5, `feature/favourites-bookmarks`
**State:** built for Android and tested on Linux, waiting for the owner's review.

## Last completed work

Favourites with their own tab, bookmarks with names, progress in the grid, and a question before bookmarks are deleted. Reopening at the last page was built in Phase 4 and is tested again here.

## Outstanding

- Nothing has been tried on a phone yet, including Phases 3 and 4. The checklists are in [TEST_PLAN.md](TEST_PLAN.md#phone-checklist-for-phase-3).
- Speed and memory on a phone are not measured, so the limits for page images are pdfrx's own.
- Reopening returns to the page, not to the exact place on it.
- Low light reverses light and dark, so a dark coloured heading becomes a light one.
- A screen reader reads the words of a link in a PDF, but the link button itself has no name. That is a gap in pdfrx.
- On iOS an original cannot be renamed, only copies inside the app.
- The proposed IDs `com.diiosolns.nizypdf` have not been checked against existing store registrations.

## Decisions by the owner

- 27 December 2026: layouts approved, PR 1 merged, repository stays public. Later the same day, PR 3 merged.

## Next step

Phase 6 on `feature/pdf-tools`, branched from `develop` after this phase is merged:

1. Fix what the phone checklists find.
2. The `outputs` table (database version 4) and the job runner: temporary file, check, move, clean-up.
3. The tools, then the decision on compression.
