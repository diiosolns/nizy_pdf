# Screens and design

Layouts approved by the owner on 27 December 2026. File names and numbers in the pictures are examples and will not ship.

## Layouts

**Home, first launch, dark theme and Favourites**
![Home, first launch, dark theme and Favourites](design/home-and-favourites.png)

**Tools, Settings (shown at full length), reader and search**
![Tools, Settings, reader and search](design/tools-settings-reader.png)

**Pages and outline, password prompt, merge and compress**
![Pages and outline, password prompt, merge and compress](design/navigation-password-merge-compress.png)

**Tool result and tablet Home**
![Tool result and tablet Home](design/result-and-tablet.png)

## Built in Phase 3

Screenshots of the real app on made-up files, drawn by the test tool, not by a phone.

| Home | Grid | Menu | Sort |
|---|---|---|---|
| ![](design/phase-3/home-light.png) | ![](design/phase-3/grid-light.png) | ![](design/phase-3/menu-light.png) | ![](design/phase-3/sort-light.png) |

| Search | Reader in Phase 3 | Password | Problem |
|---|---|---|---|
| ![](design/phase-3/search-light.png) | ![](design/phase-3/reader-light.png) | ![](design/phase-3/password-light.png) | ![](design/phase-3/problem-light.png) |

**Reader, Phase 4**

| Reader | Pages | Outline | View |
|---|---|---|---|
| ![](design/phase-4/reader-light.png) | ![](design/phase-4/pages-light.png) | ![](design/phase-4/outline-light.png) | ![](design/phase-4/view-light.png) |

| Search | Low light | Scan without text | Dark theme |
|---|---|---|---|
| ![](design/phase-4/find-light.png) | ![](design/phase-4/low-light-light.png) | ![](design/phase-4/scan-light.png) | ![](design/phase-4/reader-dark.png) |

In landscape the slider and buttons share one row.

**Favourites and bookmarks, Phase 5**

| Favourites | Grid with progress | Bookmark button | Bookmarks |
|---|---|---|---|
| ![](design/phase-5/favourites-light.png) | ![](design/phase-5/grid-light.png) | ![](design/phase-5/reader-light.png) | ![](design/phase-5/bookmarks-light.png) |

**Tools, Phase 6**

| Choose files | Merge | Split | Rotate |
|---|---|---|---|
| ![](design/phase-6/choose-light.png) | ![](design/phase-6/merge-light.png) | ![](design/phase-6/split-light.png) | ![](design/phase-6/rotate-light.png) |

| Remove pages | Images to PDF | Compress | Working |
|---|---|---|---|
| ![](design/phase-6/remove-light.png) | ![](design/phase-6/images-light.png) | ![](design/phase-6/compress-light.png) | ![](design/phase-6/working-light.png) |

| Result | Compressed | Tools | Files you made |
|---|---|---|---|
| ![](design/phase-6/result-light.png) | ![](design/phase-6/compressed-light.png) | ![](design/phase-6/tools-dark.png) | ![](design/phase-6/files-dark.png) |

**Advertising, Phase 8.** The banner is a placeholder; the real one is drawn by Google.

| Tools | Favourites | Settings where consent applies |
|---|---|---|
| ![](design/phase-8/tools-en-light.png) | ![](design/phase-8/favourites-sw-dark.png) | ![](design/phase-8/settings-en-light.png) |

**Settings and Kiswahili, Phase 7**

| Settings | In Kiswahili | Language | Clear history |
|---|---|---|---|
| ![](design/phase-7/settings-en-light.png) | ![](design/phase-7/settings-sw-dark.png) | ![](design/phase-7/language-sw-light.png) | ![](design/phase-7/clear-en-light.png) |

| Home | Reader | Tools | Privacy policy |
|---|---|---|---|
| ![](design/phase-7/home-sw-light.png) | ![](design/phase-7/reader-sw-light.png) | ![](design/phase-7/tools-sw-light.png) | ![](design/phase-7/privacy-sw-light.png) |

Share, rate and contact are built but hidden until their addresses exist.

The dark versions are in [design/phase-3](design/phase-3), [design/phase-4](design/phase-4), [design/phase-5](design/phase-5), [design/phase-6](design/phase-6), [design/phase-7](design/phase-7) and [design/phase-8](design/phase-8). Sort, search, the menu and file information had no approved layout, so they follow the approved style.

## Built in Phase 2

Screenshots of the real Flutter widgets, drawn by the test tool, not by a phone. The first two use example documents.

| Home, light | Home, dark | Home as it starts now | Settings |
|---|---|---|---|
| ![](design/phase-2/example-home-light.png) | ![](design/phase-2/example-home-dark.png) | ![](design/phase-2/app-home-light.png) | ![](design/phase-2/app-settings-light.png) |

All of them are in [design/phase-2](design/phase-2). Differences from the approved layouts:

- Icons come from the Material set that ships with Flutter, so some shapes differ slightly.
- A wide tablet shows four documents in a row instead of three.
- The missing-file outline is solid instead of dashed.
- The banner space on Tools and Favourites is left out until Phase 8.

## Components

| Component | File | Used for |
|---|---|---|
| `PageFrame` | `core/widgets/page_frame.dart` | Title, actions and scrolling content of a tab |
| `AppCard` | `core/widgets/app_card.dart` | Every rounded surface |
| `DocumentRow`, `DocumentGridTile`, `ContinueReadingCard` | `core/widgets/document_tiles.dart` | Home, Favourites and search |
| `PageThumbnail` | `core/widgets/page_thumbnail.dart` | First page, a drawn page until one is cached, or a lock |
| `showDocumentMenu`, `findDocument` | `core/documents/document_actions.dart` | Everything a document offers besides opening |
| `showSortSheet` | `core/documents/sort_sheet.dart` | Sorting |
| `MessageView` | `core/widgets/message_view.dart` | A problem with one action |
| `EmptyState` | `core/widgets/empty_state.dart` | Lists with nothing to show |
| `SettingsGroup`, `SettingsRow`, `SettingsSwitch` | `core/widgets/settings_group.dart` | Settings |
| `showChoiceSheet` | `core/widgets/choice_sheet.dart` | Picking one option |
| `confirm` | `core/widgets/confirm_dialog.dart` | A question before something is deleted |
| `ToolCard` | `features/tools/tool_card.dart` | Tools |
| `ToolFrame` | `features/tools/tool_frame.dart` | Settings of a tool, with one button below |
| `PagePicker` | `features/tools/page_picker.dart` | Choosing pages by picture |
| `NizyLogo` | `core/widgets/nizy_logo.dart` | Logo inside the app |

A component without its callback is disabled or hides that action.

## Navigation

Four tabs, always in this order: Home, Favourites, Tools, Settings. Tablets keep the same bottom tabs and use the extra width for a second column. The reader and tool flows cover the tabs.

## Behaviour

- **Home:** Open PDF is the only filled button. Continue Reading appears only when a document was read past page 1 and not to the end. That document is also in Recent, so its menu stays within reach.
- **Rows:** one tap opens. Everything else is in the overflow menu. The star appears on a row only when it is a favourite. A started document shows its page in place of the page count, or a bar in the grid.
- **Favourites:** the star is added and removed in the menu of a file or of the reader. The list shares its order with Home, and search covers every document.
- **Bookmarks:** one tap marks the page, another removes the mark. Undo is offered only when a name would be lost. Names are given in the list.
- **Reader:** one tap shows or hides the controls, and scrolling hides them. They stay while a screen reader is on. Double tap zooms in and back. Back closes the search before the document. Low light and page changes take one tap from the bottom bar.
- **Missing file:** the row stays, says what happened, and offers Find file. A tap on the row opens the menu, so it can also be removed.
- **Remove from history:** happens at once for an original. When the app holds the only copy it knows of, or bookmarks would go, it asks first. Removing the last star works the same way.
- **Tools:** choose files, adjust, then one button to run. While a tool works, Back and Stop ask first. The result screen offers Open, Share and Save to phone.
- **Choosing pages:** tapping pictures and typing ranges change the same selection. A wrong range is explained and switches the button off.
- **Files you made:** under Tools and in Settings. These files stay until the user deletes them, and deleting asks first.
- **Settings:** every change works at once. Scrolling and Zoom apply to files the user did not set differently while reading. With resuming off, Home hides Continue Reading, because the file would open on page 1.
- **Language:** follows the phone until the user chooses. Each language is listed under its own name.
- **Clear history and Clear thumbnails:** show how much there is, ask first, and turn into plain information when there is nothing to clear.

## Colour

Contrast was calculated with the WCAG formula, and `test/app/theme_test.dart` checks every pair. Body text needs 4.5:1; icons and large text need 3:1.

| Use | Light | Contrast | Dark | Contrast |
|---|---|---|---|---|
| Button, white label | `#2563EB` | 5.17 | `#2563EB` | 5.17 |
| Headings | `#0F172A` on `#F8FAFC` | 17.06 | `#F1F5F9` on `#0F172A` | 16.30 |
| Secondary text | `#64748B` on `#F8FAFC` | 4.55 | `#A3B1C6` on `#1E293B` | 6.73 |
| Links and selected tab | `#1D4ED8` on `#E8EFFD` | 5.81 | `#93B9FD` on `#24386A` | 5.73 |
| Error text | `#B91C1C` on white | 6.47 | `#FCA5A5` on `#1E293B` | 7.71 |

Three changes to the brief's palette were needed:

- `#64748B` on the dark surfaces reaches only 3.75 and 3.07, so dark secondary text is lighter.
- `#2563EB` as text on `#1E293B` reaches only 2.83, so dark links use a lighter blue. Filled buttons stay `#2563EB`.
- `#EF4444` on white is 3.76. It is used for PDF accents and icons, never for small text.

## Type, spacing and motion

The system font is used on each platform (Roboto, San Francisco), which keeps the app small and follows the user's text size. Sizes: 28 page title, 18 section, 16 body, 13 details, 12 tab labels. Spacing follows a 4-point grid with 16-point margins. Cards have 14 to 18-point corners. Movement is limited to short fades and slides and is removed when the system asks for reduced motion.

## Advertising position

The banner is under the page title on Tools and Favourites, with its height reserved, as in the approved layouts. AdMob [discourages](https://support.google.com/admob/answer/6275345) banners next to navigation buttons or between content and a bottom menu, which rules out the usual spot above the tabs. Home stays ad-free so that nothing competes with Open PDF. See [ADMOB_INTEGRATION.md](ADMOB_INTEGRATION.md).

## Logo

![](../branding/play-store-icon-512.png)

A white N on the primary blue. Its right stem is cut short and topped with a red dot, so the mark also reads as "Ni". It was drawn for this project. The source is [branding/logo.svg](../branding/logo.svg). The splash screen shows the logo on the theme's background colour.
