# Screens and design

Proposed layouts for review before Phase 2. File names and numbers in the pictures are examples and will not ship.

## Layouts

**Home, first launch, dark theme and Favourites**
![Home, first launch, dark theme and Favourites](design/home-and-favourites.png)

**Tools, Settings (shown at full length), reader and search**
![Tools, Settings, reader and search](design/tools-settings-reader.png)

**Pages and outline, password prompt, merge and compress**
![Pages and outline, password prompt, merge and compress](design/navigation-password-merge-compress.png)

**Tool result and tablet Home**
![Tool result and tablet Home](design/result-and-tablet.png)

## Navigation

Four tabs, always in this order: Home, Favourites, Tools, Settings. Tablets keep the same bottom tabs and use the extra width for a second column. The reader and tool flows cover the tabs.

## Behaviour

- **Home:** Open PDF is the only filled button. Continue Reading appears only when there is an unfinished document.
- **Rows:** one tap opens. Everything else is in the overflow menu. The star appears on a row only when it is a favourite.
- **Reader:** one tap shows or hides the controls. Low light and page changes take one tap from the bottom bar.
- **Missing file:** the row stays, says what happened, and offers Find file.
- **Tools:** choose files, adjust, then one button to run. The result screen offers Open and Share.

## Colour

Contrast was calculated with the WCAG formula. Body text needs 4.5:1; icons and large text need 3:1.

| Use | Light | Contrast | Dark | Contrast |
|---|---|---|---|---|
| Button, white label | `#2563EB` | 5.17 | `#2563EB` | 5.17 |
| Headings | `#0F172A` on `#F8FAFC` | 17.06 | `#F1F5F9` | |
| Secondary text | `#64748B` on `#F8FAFC` | 4.55 | `#A3B1C6` on `#1E293B` | 6.73 |
| Links and selected tab | `#1D4ED8` on `#E8EFFD` | 5.81 | `#93B9FD` on `#24386A` | 5.73 |
| Error text | `#B91C1C` on white | 6.47 | to choose in Phase 2 | |

Three changes to the brief's palette were needed:

- `#64748B` on the dark surfaces reaches only 3.75 and 3.07, so dark secondary text is lighter.
- `#2563EB` as text on `#1E293B` reaches only 2.83, so dark links use a lighter blue. Filled buttons stay `#2563EB`.
- `#EF4444` on white is 3.76. It is used for PDF accents and icons, never for small text.

## Type, spacing and motion

The system font is used on each platform (Roboto, San Francisco), which keeps the app small and follows the user's text size. Sizes: 28 page title, 18 section, 16 body, 13 details, 12 tab labels. Spacing follows a 4-point grid with 16-point margins. Cards have 14 to 18-point corners. Movement is limited to short fades and slides and is removed when the system asks for reduced motion.

## Advertising position

The layouts place the banner under the page title on Tools and Favourites, with its height reserved. AdMob [discourages](https://support.google.com/admob/answer/6275345) banners next to navigation buttons or between content and a bottom menu, which rules out the usual spot above the tabs. Home stays ad-free by default so that nothing competes with Open PDF. This is a proposal for Phase 8.

## Logo direction

A white N on the primary blue, with a red dot for the PDF accent. The final logo, adaptive icon and splash screen are Phase 2 work.
