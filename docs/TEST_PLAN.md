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
| 6 | Page order, rotation, originals unchanged, sizes, low storage, cancelling, clean-up | Speed and memory with large files, photo picker, saving to a folder |
| 7 | Both languages complete | Kiswahili review by a fluent speaker |
| 8 | No ads in the reader or Settings | Test ads, consent, offline |
| 9 | The real app on an emulator, the start of the release build | Full matrix, speed, memory, app size |
| 10 | Length of the store texts, the App Bundle, the iOS archive | The version from Google Play's internal testing |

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

## Phone checklist for Phase 4

1. Scroll a long PDF fast, pinch, and double tap. Say if it stutters.
2. Scroll hides the controls and one tap brings them back.
3. Drag the page slider. Open Pages, choose a thumbnail, then jump to a number, then use Outline.
4. In View, try horizontal scrolling, both zoom choices and rotation. Close the app fully and reopen the file: page and view are the same.
5. Long press a word, stretch the selection and copy it into another app.
6. Search a word and step through the matches with the keyboard open. Then search in a scan.
7. Turn on Low light in a text PDF and in a scan.
8. Tap a web link. The address is shown before the browser opens.
9. Print to "Save as PDF" and open the result. Do the same with a PDF that has a password.
10. Share from the reader. Turn the phone sideways while reading.

## Phone checklist for Phase 5

1. Install over the Phase 4 test app. Recent files and their pages are still there.
2. In the menu of a file on Home, choose Add to favourites. It appears on the Favourites tab.
3. Remove that file from history. It leaves Home and stays in Favourites.
4. While reading, tap Bookmark on two pages. Open Pages, then Bookmarks, and give one a name.
5. Close the app fully and reopen the file: it opens on the last page, and both bookmarks lead to their pages.
6. Tap Bookmark on the named page to remove it, then Undo.
7. Stop in the middle of a file and go Home. Continue reading shows it, and the grid shows a bar.
8. Read a file to its last page. It leaves Continue reading.

## Phone checklist for Phase 6

1. Install over the Phase 5 test app. Files, favourites and bookmarks are still there.
2. Merge three PDFs and drag them into another order. Open the result and check the order.
3. Split a PDF by ranges, then into files of two pages.
4. Extract, rotate and remove a few pages. The original stays as it was.
5. Make a PDF from photos taken upright and sideways. All of them stand the right way up.
6. Compress a scan or a photo PDF at each level. Compare the sizes, zoom into the pictures, and say how long it took.
7. Compress a long file and tap Stop. Nothing new appears under Files you made.
8. Use a tool on a PDF with a password. The result opens without one.
9. Share a result to WhatsApp, and use Save to phone. The file appears in the folder you chose.
10. Delete a file under Files you made.

## Phone checklist for Phase 7

1. Install over the Phase 6 test app. Files, favourites and bookmarks are still there.
2. Set the phone to Kiswahili and start the app: it is in Kiswahili. Choose English in the app, close it fully and start it again: it stays in English.
3. Read the Kiswahili on every screen and note words that sound wrong, or that are cut off.
4. In Settings choose horizontal scrolling. A file you never changed opens that way.
5. Turn off Resume where I stopped. A file opens on page 1.
6. Turn on Keep screen on while reading and leave a file open longer than the phone's screen timeout. On Home the screen switches off as usual.
7. Clear thumbnails, then open a file: its picture comes back.
8. Clear history. Favourites and Files you made stay, and the originals are still in Downloads.
9. Read the privacy policy in both languages.

## Phone checklist for Phase 8

1. Install over the Phase 7 test app. Files, favourites and bookmarks are still there.
2. Start the app with a connection. Home has no ad, and opening a file is as fast as before.
3. Open Tools. After a moment a banner marked as a test ad appears under the title, and the cards do not move.
4. Open a file, read it and go back. There is no ad in the reader.
5. Open Favourites with at least one file, scroll, and open the sort menu.
6. Use a tool from start to end. No ad appears.
7. Turn on flight mode, close the app fully and start it. Tools works and shows no ad and no message.
8. Turn the phone sideways on Tools. The ad goes, and returns when the phone is upright.
9. Tap the test ad. The browser opens, and Back returns to the app.
10. For the consent form, follow the steps in [ADMOB_INTEGRATION.md](ADMOB_INTEGRATION.md#consent).

## Phone checklist for Phase 9

The Phase 9 test app replaces the one of Phase 8, which stopped at its start. Everything of the earlier checklists can be tried with it. The most important points:

1. Install it over the app you have. It starts and stays open. Files, favourites and bookmarks are still there.
2. Open a PDF from WhatsApp, once with Nizy PDF closed and once with it running.
3. Open the longest PDF you have. Scroll fast, search a word near its end, and say if it stutters.
4. Open Tools with a connection. A test ad appears under the title.
5. Print a page, and make a PDF from two photos.

On an iPhone the same points apply, once there is a way to install the app there.

## Phone checklist for Phase 10

1. Uninstall the earlier test app first. It has another key, so the store version does not install over it. Files made in it are deleted; save them before.
2. Install the app from the internal testing link of Google Play. Settings shows version 1.0.0.
3. Go through the Phase 9 list once more.
4. Compare the app with the store page: every function named there works.

## Automated test on a phone

`integration_test/app_test.dart` runs the real app with nothing faked: it opens a 300-page file, scrolls, searches, marks a page, comes back to it and opens a second file. With `--profile` on a connected phone it also writes times and memory to `build/integration_response_data.json`. It adds two documents to the app's lists. The command is in [BUILD_AND_DEPLOYMENT.md](BUILD_AND_DEPLOYMENT.md#commands).

## Test files

Small, large, image-heavy, scanned, encrypted and corrupt PDFs, from Phase 3. Generated files are preferred, so that no private document enters the repository. `python3 tool/generate_test_files.py` writes those in `test/fixtures`.

## Devices needed

A low-end Android phone and an iPhone. None is available yet. Phase 9 used an Android 9 emulator without hardware acceleration: it shows whether things work, but its times are many times longer than a phone's.
