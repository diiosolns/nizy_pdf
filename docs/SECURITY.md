# Security

A PDF is treated as untrusted input, and what the user reads is treated as private.

## What the app can reach

- No storage permission. It reads only files the user picks or sends to it.
- Android accepts only `content://` addresses from other apps. A `file://` address could point at the app's own data, so it is ignored.
- On Android the app asks for write access to a picked file only so that Rename can work. Contents of an original are never written.
- Access to a file is given back when its entry is removed.

## What is stored on the phone

| Data | Where | Kept until |
|---|---|---|
| Names, sizes, dates, last page | `library/library.sqlite` in private storage | The document is removed |
| Copies of files from apps that lend them only for a moment | `library/copies` in private storage, under random names | The document is removed, or the copies pass 500 MB and it is the oldest non-favourite |
| Pictures of first pages | Cache folder, at most 300 | The document is removed, or the system clears the cache |

The `library` folder is left out of Android and iCloud backups and device transfers. Files saved by the app are not encrypted beyond what the phone's own storage encryption gives.

Deleting a private copy frees its space but does not overwrite it.

## Passwords

A password goes from the text field to the PDF engine and is not saved, logged or offered to a password manager by the app. The first page of a locked document is never drawn in lists. A locked file from a messaging app is copied still locked.

## Documents

- PDFium is built without a JavaScript engine on Android. The iOS build is checked in Phase 4.
- Links inside a document do nothing yet. Phase 4 adds them, with the address shown first.
- Damaged, empty and non-PDF files are refused with a message and are not added to the list.

## Logs

Errors between Android, iOS and Dart carry only a code, because the system's own messages can contain file names. The PDF package writes its name for a document to the log, so the app gives it a number instead of the path.

## Sharing

The Android file provider covers only `library/copies` and is not exported. A shared file is lent to the app the user chooses.

## Reporting a problem

Tell the owner privately, not in a public issue. A contact address is added in Phase 7.
