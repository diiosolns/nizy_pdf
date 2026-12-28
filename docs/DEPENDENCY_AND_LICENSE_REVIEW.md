# Dependency and licence review

Versions, licences and dates come from pub.dev on 27 December 2026.

## PDF library

| | pdfrx 3.9.1 | Syncfusion 36.1.30 | pdfx 2.11.1 | flutter_pdfview 2.9.0 |
|---|---|---|---|---|
| Engine | PDFium, same on both platforms | Own viewer plus Dart PDF library | Android PdfRenderer and iOS system renderer | Jetpack `androidx.pdf` and iOS PDFKit |
| Licence | MIT (PDFium: BSD-style and Apache 2.0) | Commercial, or free community licence with limits | MIT | MIT |
| Search and text selection | Yes | Yes | Not in its documentation | Yes |
| Password prompt | Yes | Yes | Not in its documentation | Yes |
| Merge, reorder, rotate, remove | Yes, in the same package | Yes, second package | No | No |
| Tested here | Yes | No | No | No |

**Choice: pdfrx.** One permissively licensed engine covers reading, repairing and unlocking. The page tools build on it with the app's own code, see [Compression](#compression).

**Syncfusion** is the closest alternative. Its [community licence](https://www.syncfusion.com/products/communitylicense) requires under 1 million USD yearly revenue, at most 5 developers and 10 employees, and no more than 3 million USD of outside funding. It ends when any limit is passed. That is a restrictive dependency, so it is not used.

**flutter_pdfview** is a capable reader, but it uses a different engine on each platform, so the same file can look or behave differently. Neither it nor **pdfx** documents page editing, so every tool would need a second engine.

### Trial results

Run on Linux x64 with Dart 3.14.4 and generated test files, so the times show that the calls work and are **not** phone performance.

| Check | Result |
|---|---|
| Open a 1,000-page text PDF | 94 ms, or 3 ms with progressive loading |
| Render 50 pages at 1080 px wide | 157 ms, process memory grew by 19 MB |
| Find text on one of 1,000 pages | Correct page, 1.1 s |
| AES-256 locked file: right, wrong and no password | Opens, refused, refused |
| Restricted file | Copy, print and assembly flags read correctly |
| Truncated, non-PDF, empty and missing files | Clear exception each time, no crash |
| Merge with a chosen order; rotate 90, 180, 270; remove; extract 10 pages | Correct, checked again with a separate library (pypdf) |
| JPEG to PDF | Works, about 1 KB added |
| Save a photo PDF again | 8,785,973 to 8,785,601 bytes, so this is not compression |

Android library size, from the exact PDFium build pdfrx uses: arm64 6.6 MB (3.3 MB compressed), 32-bit arm 4.3 MB (2.7 MB compressed). The 64-bit libraries are aligned for 16 KB pages, which Google Play [requires](https://developer.android.com/16kb-page-size).

### Things to watch

- pdfrx is mainly one person's work and releases often; 3.9.1 came out the day before this review. We pin an exact version and upgrade on purpose.
- It needs iOS 15, Flutter 3.50 and a C toolchain at build time.
- The app must use the `material_ui` theme, or pdfrx's menus will not match it.

## Compression

pdfrx cannot compress images. The candidate is **pdf_manipulator 6.0.9** (MIT, Rust engine).

| File | Keep quality | Balanced (150 ppi) | Smallest |
|---|---|---|---|
| Six-page photo PDF, 8.79 MB | 8.78 MB | 1.32 MB | 0.38 MB |
| 1,000-page text PDF, 816 KB | 563 KB | 563 KB | 563 KB |

The photos were soft generated images, so real photos will shrink less. The engine costs app size: its README lists about 8.7 MB for the core plus 2.5 MB for image work, and 25.7 MB for the full build. Leaving features out needs a Rust toolchain at build time. It is also far less used than pdfrx (about 10,600 downloads in 30 days, against 905,000).

**Decision in Phase 6:** pdf_manipulator is not used. The app's own code does the same work for the common picture types without adding an engine. It shrinks pictures with the phone's decoder and the `image` package, and packs the rest of the file more tightly.

| File, measured on Linux | Before | Keep quality | Balanced | Smallest |
|---|---|---|---|---|
| Photo PDF | 26.6 MB | 21.3 MB | 2.18 MB | 0.76 MB |
| 300-page text PDF | 146 KB | 66 KB | 66 KB | 66 KB |

These are generated files too. Pictures in CMYK, with a colour table, in JPEG 2000 or in fax formats are left as they are.

pdfrx can join pages itself, but it stored the fonts again for every page: 300 pages of the 146 KB text PDF became 3.9 MB. The app's own code keeps shared fonts and pictures once.

## Other packages

| Purpose | Package | Licence |
|---|---|---|
| State | flutter_riverpod 3.5.0 | MIT |
| Navigation | go_router 18.2.1 | BSD-3 |
| Database | drift 2.36.0, sqlite3 3.9.4 (dev: drift_dev, build_runner) | MIT |
| Preferences | shared_preferences 2.5.6 | BSD-3 |
| Interface | material_ui 1.14.0 (brings in cupertino_ui) | BSD-3 |
| JPEG encoding for compression and pictures | image 4.15.1 | MIT |
| Image picking | image_picker 1.2.4 | Apache 2.0, BSD-3 |
| Ads and consent | google_mobile_ads 9.3.0 | Apache 2.0 |
| Keep awake | wakelock_plus 1.8.2 | BSD-3 |
| Paths, links, app version | path_provider 2.1.7, path, url_launcher 6.3.3, package_info_plus 10.2.2 | BSD-3 |
| Native memory for reading files | ffi | BSD-3 |
| Store rating | in_app_review 2.0.12 | MIT |
| Languages, hashing | intl 0.20.3, crypto 3.0.8 | BSD-3 |

These resolve together on Flutter 3.50.4. Phase 2 installs only flutter_riverpod, go_router, material_ui, shared_preferences, package_info_plus and intl; the rest join in the phase that needs them. Phase 3 adds pdfrx, drift, sqlite3, path_provider, path, crypto and ffi, and Robolectric (MIT) for Android tests only. All of them build for Android and iOS. Phase 4 adds url_launcher. Phase 6 adds image and image_picker. Phase 8 adds google_mobile_ads, which brings in webview_flutter (BSD-3) and Google's closed advertising and consent SDKs. Phase 9 adds integration_test (BSD-3), a part of Flutter that is used only for tests and is not in the finished app. The `pdf` package planned for pictures was not needed.

**Not used**

- `app_tracking_transparency`, because the app does not ask iPhone users for tracking permission.
- `file_picker` for documents, because it does not handle lasting access to a picked file for us. A small channel of our own does (see the architecture).
- `drift_flutter`, because opening the database takes one line without it.
- `printing`, because it takes the whole file as one block of memory. The document channel gives the file to the system's print screen instead.
- `share_plus`, because it needs a file path. On Android the originals have none and would have to be copied to be shared.
- `receive_sharing_intent`, because the same channel already receives files from other apps.

No planned package is paid or restrictive. AdMob has its own terms of service in addition to the package licence.
