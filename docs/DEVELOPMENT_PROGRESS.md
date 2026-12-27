# Development progress

**Current phase:** 2, `feature/ui-design-system`
**State:** built for Android and tested on Linux, waiting for the owner's review

## Last completed work

Flutter project, platform settings, logo, icons, splash, both themes, four tabs, theme setting, shared components, and the Home and Tools layouts. Home and Tools have no working actions yet, so Open PDF and the tool cards are disabled.

## Outstanding

- The Android app builds but has not been started on a phone. The iOS app has not been built, because that needs macOS.
- The proposed IDs `com.diiosolns.nizypdf` have not been checked against existing store registrations.

## Decisions by the owner

- 27 December 2026: layouts approved, PR 1 merged, repository stays public.

## Next step

Phase 3 on `feature/file-management`, branched from `develop`:

1. Prototype reading a PDF straight from an Android content URI, because the storage design depends on it.
2. Add Drift with the tables in [DATABASE_DESIGN.md](DATABASE_DESIGN.md) and migration tests.
3. Write the document access channel in Kotlin and Swift.
4. Feed `HomeView` in `lib/features/home/home_view.dart` with real documents, and add search, sorting and the overflow menu.
