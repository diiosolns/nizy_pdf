# Development progress

**Current phase:** 3, `feature/file-management`
**State:** built for Android and tested on Linux, waiting for the owner's review

## Last completed work

Opening PDFs from the picker and from other apps, the document database, Home with recents, search, sorting and thumbnails, and the document menu. The reader is basic: it scrolls, zooms, asks for passwords and returns to the last page.

## Outstanding

- Nothing has been tried on a phone yet. The checklist is in [TEST_PLAN.md](TEST_PLAN.md#phone-checklist-for-phase-3).
- The iOS code has never been compiled, because that needs macOS. The `Checks` workflow does it on the first pull request.
- On iOS an original cannot be renamed, only copies inside the app.
- The proposed IDs `com.diiosolns.nizypdf` have not been checked against existing store registrations.

## Decisions by the owner

- 27 December 2026: layouts approved, PR 1 merged, repository stays public.

## Next step

Phase 4 on `feature/pdf-reader`, branched from `develop`:

1. Fix what the phone checklist and the iOS build find.
2. Extend `lib/features/reader`: auto-hiding controls, fit width and page, horizontal scrolling, jump to page, page thumbnails, outline, rotation, low light, text selection, search and printing.
3. Add the reading settings to `reading_states` as database version 2, with a migration test.
4. Measure speed and memory on a low-end phone. Reading through a file descriptor uses Dart's main thread, so check scrolling in large files first.
