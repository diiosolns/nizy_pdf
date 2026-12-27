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

## Test files

Small, large, image-heavy, scanned, encrypted and corrupt PDFs, from Phase 3. Generated files are preferred, so that no private document enters the repository.

## Devices needed

A low-end Android phone from Phase 4 and an iPhone by Phase 9. None is available yet.
