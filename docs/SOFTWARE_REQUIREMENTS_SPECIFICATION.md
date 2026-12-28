# Software requirements

## Purpose

Nizy PDF lets people open, read and make simple changes to PDF files on Android and iOS phones and tablets, including low-end phones and phones with no connection. Opening and reading a file must stay fast and free of interruptions.

## Principles

1. Opening a PDF is the main action everywhere it appears.
2. The original file is never changed or deleted without explicit confirmation.
3. Everything except advertising works offline. No document, file name or metadata leaves the device.
4. The app asks only for the access it needs, at the moment it needs it.

## Functional requirements

IDs are stable. Tests and pull requests refer to them.

### Files (Phase 3, Phase 5 for favourites)

| ID | Requirement |
|---|---|
| FIL-1 | Open PDFs through the system document picker, covering local storage, Downloads and installed cloud providers. |
| FIL-2 | Open PDFs sent from other apps, both when Nizy PDF is closed (cold) and already running (warm). Go straight to the reader or password prompt. |
| FIL-3 | Keep access to a picked file after restart where the platform allows it. Otherwise make a private copy. |
| FIL-4 | Opening the same file again updates its entry and does not create a duplicate. |
| FIL-5 | List recents with thumbnail or PDF icon, name, size, page count, last opened date, progress and favourite state. |
| FIL-6 | Search recent, imported and favourite files by name. |
| FIL-7 | Sort up or down by name, size, last opened and, where known, modified date. Switch between list and grid. |
| FIL-8 | Offer favourite, share, rename (only when the provider permits it), file information and remove from history. |
| FIL-9 | Removing an entry from recents or favourites never deletes the original. |
| FIL-10 | Mark missing or inaccessible files and offer to find them again. |
| FIL-11 | Show Continue Reading for the last unfinished document, and a helpful empty state on first launch. |

### Reader (Phase 4, Phase 5 for bookmarks and progress)

| ID | Requirement |
|---|---|
| RDR-1 | Render only the pages near the screen. Scroll vertically by default, with a horizontal option. |
| RDR-2 | Pinch and double-tap zoom, fit width and fit page. |
| RDR-3 | Page count, jump to page, page thumbnails and outline. |
| RDR-4 | Add, name, open and remove bookmarks. |
| RDR-5 | Hide controls while reading and show them with one tap. |
| RDR-6 | Rotate the view, low-light mode, share and print. |
| RDR-7 | Restore the last page and view settings after restart. |
| RDR-8 | Prompt for a password when needed, explain a wrong one, and never store it. |
| RDR-9 | Respect the document's permissions for copying, printing and page assembly. |
| RDR-10 | Select and copy text. Search with highlighted results and next/previous. |
| RDR-11 | Say so when a document has no searchable text. |
| RDR-12 | No advertising anywhere in the reader. |

### Tools (Phase 6)

| ID | Requirement |
|---|---|
| TLS-1 | Merge PDFs in a chosen order. |
| TLS-2 | Split by page ranges, extract chosen pages, and remove pages after a preview. |
| TLS-3 | Rotate chosen pages by 90, 180 or 270 degrees. |
| TLS-4 | Turn ordered images into a PDF with page size and orientation choices. |
| TLS-5 | Compress with clear quality choices, showing input and output size. If the result is not smaller, say so and save nothing. |
| TLS-6 | Reject invalid ranges and empty outputs, and check free space first. |
| TLS-7 | Save as a new file. Overwriting needs explicit confirmation. |
| TLS-8 | Show progress and allow cancelling where practical. Leave no partial files after failure or cancelling. |
| TLS-9 | Open or share the result. |

### Settings and privacy (Phase 7)

| ID | Requirement |
|---|---|
| SET-1 | English and Kiswahili. Light, dark and system themes. |
| SET-2 | Default scrolling and zoom, resume reading, keep screen awake. |
| SET-3 | Clear history, clear thumbnails, manage generated files. |
| SET-4 | Privacy policy, ad choices where they apply, version, rate, share, developer contact and licences. An item stays hidden until it works. |

### Advertising (Phase 8)

| ID | Requirement |
|---|---|
| ADS-1 | At most one anchored adaptive banner on Favourites or Tools, with its height reserved in advance. |
| ADS-2 | No ads at launch, on exit, during opening, reading or processing, between screens, or in Settings. |
| ADS-3 | Test ad IDs until the owner supplies production configuration and approves activation. |
| ADS-4 | Ask for consent, where it applies, before requesting an ad. Never use document data for targeting. |
| ADS-5 | No connection or no ad leaves the app working normally with no error. Startup never waits for ads. |
| ADS-6 | Native ads are not built until the owner has reviewed them. |

## Quality requirements

| ID | Requirement |
|---|---|
| QLT-1 | Text contrast of at least 4.5:1 in both themes. Touch targets of at least 48 by 48. |
| QLT-2 | Usable at 200% text size, with TalkBack and VoiceOver, in portrait and landscape, on phones and tablets. |
| QLT-3 | Corrupt, locked, missing, revoked or unsupported files, and low storage, produce a clear message and no crash or data loss. |
| QLT-4 | Caches have fixed limits. |
| QLT-5 | Speed, memory and size targets are set in Phase 4 from measurements on a real low-end phone. None are claimed before that. |

## Out of scope for this version

Subscriptions, annotations, signatures, OCR, scanning, form filling, creating passwords, Word conversion and cloud sync.
