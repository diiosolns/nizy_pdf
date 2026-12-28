# Database design

SQLite through Drift, one file in private app storage. Times are UTC milliseconds. Foreign keys are on.

```mermaid
erDiagram
  documents ||--o| reading_states : has
  documents ||--o{ bookmarks : has
  documents ||--o| outputs : "made by a tool"
```

The tables are in `lib/data/database/library_database.dart`. Version 1 had `documents` and `reading_states`. Version 2 adds the view columns to `reading_states`, version 3 adds `bookmarks`, and version 4 adds `outputs`.

## documents

| Column | Type | Notes |
|---|---|---|
| id | integer, primary key | |
| source_uri | text, unique, nullable | Android content URI or iOS file URL. Empty for a copy of a borrowed file, because the lender may reuse the address. |
| bookmark | blob, nullable | iOS security-scoped bookmark |
| private_file | text, nullable | File name inside `library/copies`, never a full path, because the iOS container moves between installs |
| access | text | `persistent`, `temporary`, `privateCopy` or `generated` |
| display_name | text | |
| size_bytes | integer, indexed, nullable | |
| modified_at | integer, nullable | Many providers do not supply it |
| page_count | integer, nullable | Unknown until the first opening |
| locked | boolean | Opening it needs a password |
| fingerprint | text, nullable | SHA-256, calculated only when another file has the same size |
| thumbnail_file | text, nullable | File name in the thumbnail cache |
| missing | boolean | The file was not found at the last check |
| added_at | integer | |
| last_opened_at | integer, nullable | |
| in_history | boolean | False until the first successful opening |
| favourited_at | integer, nullable | Empty means not a favourite |

At least one of `source_uri` and `private_file` is set. Search and sorting run in Dart on the list that is already in memory, so there is no search column.

## reading_states

| Column | Type | Notes |
|---|---|---|
| document_id | integer, primary key, foreign key | Deleted with the document |
| page | integer | Starts at 1 |
| scrolling | text, nullable | `vertical` or `horizontal`, added in version 2 |
| fit | text, nullable | `width` or `page`, added in version 2 |
| turns | integer | Quarter turns to the right, 0 by default, added in version 2 |
| updated_at | integer | |

Kept apart from `documents` because it is written often while reading. Writes are grouped by the second and also happen when the app goes to the background. Empty view columns mean that the user has not chosen, so the defaults of Phase 7 will apply. The exact zoom and position on the page are not kept.

## bookmarks

| Column | Type | Notes |
|---|---|---|
| id | integer, primary key | |
| document_id | integer, foreign key | Deleted with the document |
| page | integer | Unique together with `document_id` |
| label | text, nullable | The name the user gave it |
| created_at | integer | |

Added in version 3. A bookmark stays when the file is replaced by a shorter one, and is then shown as no longer in the file.

## outputs

Files made by the tools. The file itself is a row in `documents` with `access` set to `generated`, so opening, favourites, bookmarks and sharing work as for any other.

| Column | Type | Notes |
|---|---|---|
| document_id | integer, primary key, foreign key | Deleted with the document |
| tool | text | `merge`, `split`, `extract`, `images`, `rotate`, `remove` or `compress` |
| created_at | integer | |

Added in version 4. The source files are not recorded.

## Rules

- **Remove from history** clears `in_history`. The row and private copy are deleted only when the document is not a favourite.
- **Remove favourite** clears `favourited_at`, with the same rule in reverse.
- **Asking first:** when either of these would delete a private copy or bookmarks, the app asks.
- **Missing file found as one already listed:** the listed entry stays. It takes over the star, page and bookmarks of the missing one, unless it has its own.
- **Clear history** applies the first rule to every row. It never touches original files or `outputs`.
- **Same file again:** matched by address first, then by size and fingerprint. Two lasting originals with the same contents but different names stay two documents.
- **Private copies** may use 500 MB together. Beyond that, the ones opened longest ago are removed with their entries, but never a favourite, a document with bookmarks, or the newest one.
- **Files made by a tool** are deleted only when the user asks. They stay when they leave history or lose their star, do not count towards the 500 MB, and are never merged with a file that has the same contents.
- **Start-up** deletes entries that never opened and files no entry refers to.
- Passwords are never stored. The thumbnail of a locked document is not cached, and its card shows a lock icon.

## Settings

Simple preferences live in SharedPreferences: language, theme, low light, scrolling, zoom, resume reading, keep awake, list or grid, and sorting.

## Migrations

`schemaVersion` is 4. To change a table:

1. Change the table and raise `schemaVersion`.
2. Run `dart run build_runner build`, then `dart run drift_dev make-migrations`. It saves the new schema in `drift_schemas/` and writes the step-by-step helper. Delete the example test it adds to `test/drift/library`.
3. Add the step, and a test that upgrades real data from each earlier version.
4. Run `dart run drift_dev schema generate --data-classes --companions drift_schemas/library test/drift/library/generated`.

`test/data/migration_test.dart` upgrades each earlier version with data in it. `test/data/library_database_test.dart` fails when a table changes without a new snapshot. A failed migration must not delete the database.
