# Test plan

Results are recorded in [TEST_RESULTS.md](TEST_RESULTS.md). A check that was not run is listed as not run.

## Every phase

`dart format`, `flutter analyze` with no issues, and `flutter test`. Every new screen is tested on a small phone, in landscape and on a tablet, with text at 200%, in both themes, and against Flutter's accessibility guidelines for touch size, labels and contrast.

## By phase

| Phase | Automated | On a device |
|---|---|---|
| 2 | Tabs, Back, theme and restart, contrast, layouts | Icon shapes, splash, start in both themes |
| 3 | Database migrations, sorting, search, duplicate files | Picker, opening from other apps (app closed and running), withdrawn access |
| 4 | Passwords, search, page position | Scrolling, zoom, rotation, printing, memory |
| 5 | Favourites, bookmarks, resume | Restart |
| 6 | Page order, rotation, originals unchanged, clean-up | Low storage, cancelling |
| 7 | Both languages complete | Kiswahili review by a fluent speaker |
| 8 | No ads in the reader or Settings | Test ads, consent, offline |
| 9 | Integration tests | Full matrix, speed, memory, app size |

## Phone checklist for Phase 3

1. Tap Open PDF, choose a file from Downloads and scroll it.
2. Go back. The file is on top of Recent with a picture of its first page.
3. Close the app fully, start it, and open the file again from Recent.
4. In WhatsApp or Telegram, open a PDF and choose Nizy PDF, once with the app closed and once with it running.
5. Restart the phone and open that WhatsApp file from Recent.
6. Share a PDF to Nizy PDF from the file manager.
7. Rename a file, share it, and remove it from history. The original must still be in Downloads.
8. Delete or move an original with the file manager. Recent then says so and offers Find file.
9. Open a PDF that has a password.

## Test files

Small, large, image-heavy, scanned, encrypted and corrupt PDFs, from Phase 3. Generated files are preferred, so that no private document enters the repository. `python3 tool/generate_test_files.py` writes those in `test/fixtures`.

## Devices needed

A low-end Android phone from Phase 4 and an iPhone by Phase 9. None is available yet.
