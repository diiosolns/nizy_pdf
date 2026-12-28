# Changelog

This file follows [Keep a Changelog](https://keepachangelog.com/) and the project uses semantic versioning.

## [Unreleased]

Will be 1.0.0, the first release.

### Added

- Signing for Google Play, the iOS archive and its privacy file (Phase 10).
- Store texts, pictures and submission guides.
- A test that drives the real app on a phone, and a check on GitHub that the finished Android app starts (Phase 9).
- Test ads (Phase 8): one banner on Tools and on Favourites, with Google's test IDs. None on Home, in Settings, while reading or in a tool.
- Consent before the first ad where the law requires it, and Ad privacy choices in Settings.
- The advertising part of the privacy policy, in both languages.
- Kiswahili (Phase 7): every text in the app, chosen in Settings or taken from the phone.
- Settings for scrolling, zoom, resuming where you stopped, and keeping the screen on while reading.
- Clear history and Clear thumbnails. Clear history first says which copies and bookmarks would go.
- A privacy policy inside the app, in both languages.
- Rate, share and contact in Settings. They stay hidden until their addresses are filled in.
- Tools (Phase 6): merge and reorder, split, extract, rotate, remove pages, images to PDF, and compress. All of them work offline.
- A page picker that takes taps or typed ranges and shows the result before anything is saved.
- Three compression levels with the size before and after. A copy that is not smaller is not saved.
- Progress and Stop while a tool works. A stopped or failed job leaves nothing behind.
- Files you made: a list to open, share, save to the phone, rename or delete the new files.
- Database version 4, with a migration that keeps existing data.
- Favourites (Phase 5): add or remove a star in a file's menu or in the reader, with a sorted list on its own tab.
- Bookmarks: mark a page with one tap, name it, and return to it from the list beside Pages and Outline.
- Reading progress as a bar in the grid.
- A question before a removal that would delete bookmarks.
- Database version 3, with a migration that keeps existing data.
- Reader (Phase 4): controls that hide while reading, page slider, jump to page, page thumbnails and outline.
- Vertical or horizontal scrolling, fit width or page, double-tap zoom and rotation, remembered for each document.
- Low light, which leaves pictures as they are unless the document is a scan.
- Text selection, copying, and search with highlighted matches. A scan without text is explained.
- Printing on Android and iOS, and sharing from the reader.
- Links: inside the document at once, to other apps after a confirmation.
- Database version 2, with a migration that keeps existing data.
- Open PDFs from the system picker and from other apps, whether Nizy PDF is closed or running (Phase 3).
- Home with Continue reading, recent files with first-page pictures, search, sorting, and list or grid.
- Share, rename, file information, remove from history, and finding a file that moved.
- A basic reader with vertical scrolling, zoom, password prompt and return to the last page.
- Local database, private copies of borrowed files, and clean-up of leftovers.
- Flutter project for Android and iOS, with the application and bundle ID each set in one file (Phase 2).
- Logo, adaptive and themed Android icon, iOS icons and splash screen.
- Light and dark themes, and a theme setting that is remembered.
- Four tabs, shared components, and the Home and Tools layouts, ready for real data.
- Requirements, architecture, database design, screen layouts, dependency review and roadmap (Phase 1).

### Changed

- The version is 1.0.0. The privacy policy says that data for ads is encrypted on its way to Google.
- Long documents from other apps are ready faster, because files up to 16 MB are read into memory once.
- Home draws its list again only once when several files are missing.
- The app can now use the internet, for ads only. Documents still never leave the phone by themselves.
- The titles of Tools and Favourites stay in place while the list scrolls, except on low screens.

### Fixed

- The finished Android app of Phase 8 stopped at its start. The build had removed a part that the advertising SDK needs.
- Nizy PDF no longer appears in its own share sheet.
- Changing only the zoom of a document also fixed its scrolling, so a later change in Settings would not have reached it.
- A long match count could push the search field out of a small screen.
- A missing file that was found as a document already in the list lost its star and page. The listed document now takes them over, and the reader opens it.
