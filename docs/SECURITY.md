# Security

A PDF is treated as untrusted input, and what the user reads is treated as private.

## What the app can reach

- No storage or photo permission. It reads only files and pictures the user picks or sends to it.
- Android accepts only `content://` addresses from other apps. A `file://` address could point at the app's own data, so it is ignored.
- On Android the app asks for write access to a picked file only so that Rename can work. Contents of an original are never written.
- Access to a file is given back when its entry is removed.

- Since Phase 8 the Android app has the internet permission, only because of ads. No code of the app itself opens a connection.
- The advertising SDK also brings permissions for the advertising ID, for looking up the network state, for keeping the phone awake and for foreground services. Android grants all of them without a question. Of the app's own parts, only the main screen can be started by other apps; three more from Google's libraries are open to the system alone.
- Google's advertising SDK runs inside the app. The app gives it no file, name or text, and it starts only when Tools or Favourites is opened. See [ADMOB_INTEGRATION.md](ADMOB_INTEGRATION.md).

## What is stored on the phone

| Data | Where | Kept until |
|---|---|---|
| Names, sizes, dates, favourites, last page and view, bookmarks and their names | `library/library.sqlite` in private storage | The document is removed |
| Copies of files from apps that lend them only for a moment | `library/copies` in private storage, under random names | The document is removed, or the copies pass 500 MB and it is the oldest without a star or bookmarks |
| Pictures of first pages | Cache folder, at most 300 | The document is removed, the user clears them in Settings, or the system clears the cache |
| Language, theme and other settings, without any file names | The system's preferences storage, which phone backups may include | The app is removed |
| Answers about ad consent, and data of Google's advertising SDK | Private storage of the app, written by Google's SDKs | The app is removed |
| Files made by the tools | `library/copies` in private storage, under random names | The user deletes them |
| Working files of a tool, among them unlocked copies of locked documents | `library/working` in private storage | The job ends, fails or is stopped, or the next start |
| An unlocked copy of a locked document, only while it prints | Cache folder, under a random name | The print screen closes, or the next start if the app was stopped |

The `library` folder is left out of Android and iCloud backups and device transfers. Files saved by the app are not encrypted beyond what the phone's own storage encryption gives.

Deleting a private copy frees its space but does not overwrite it.

**Clear history** in Settings deletes the entries, private copies and first-page pictures of all documents that are not favourites, with their page and bookmarks. Originals and files made by the tools stay.

The [privacy policy](PRIVACY_POLICY.md) describes this for users.

## Passwords

A password goes from the text field to the PDF engine and is not saved, logged or offered to a password manager by the app. The first page of a locked document is never drawn in lists. A locked file from a messaging app is copied still locked.

## Documents

- PDFium is built without a JavaScript engine on both platforms, so scripts in a PDF cannot run. On Android the build settings say so. The iOS library contains PDFium's stand-in for builds without scripts and no trace of the V8 engine.
- A link to outside the document shows its full address and asks first. Only `http`, `https`, `mailto` and `tel` can be opened, always in another app.
- When the author forbids copying or printing, the reader refuses it and says why.
- Damaged, empty and non-PDF files are refused with a message and are not added to the list.

- Tools are refused when the author forbids copying, printing or rearranging, because the new file would lift those limits.

## Tools

- Everything is done on the phone. Nothing is uploaded.
- Originals are only read. Every tool saves a new file.
- A file made from a locked PDF has no password. The screen says so before the work starts.
- Pages that were removed or left out are really gone from the new file, with their text, pictures and form answers.
- Pictures go into a PDF without the place, time and camera data that phones store in them. The app's copies of the picked pictures are deleted when the tool closes.
- Save to phone puts a copy where the user chooses. From then on, other apps with access to that folder can read it.
- The packed parts of a PDF have a size limit when unpacked, so a file made to fill the memory is refused.

## Logs

Errors between Android, iOS and Dart carry only a code, because the system's own messages can contain file names. The PDF package writes its name for a document to the log, so the app gives it a number instead of the path.

## Printing

The document goes to the phone's own print screen, and from there to the printer or print service the user picks. Print services cannot ask for a password, so a locked document is printed from a temporary unlocked copy.

## Sharing

The Android file provider covers only `library/copies` and is not exported. A shared file is lent to the app the user chooses.

## Reporting a problem

Tell the owner privately, not in a public issue. A contact address is added once the owner has chosen one.
