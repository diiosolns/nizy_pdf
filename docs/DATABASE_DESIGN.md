# Database design

SQLite through Drift, one file in private app storage. Times are UTC milliseconds. Foreign keys are on.

```mermaid
erDiagram
  documents ||--o| reading_states : has
  documents ||--o{ bookmarks : has
  documents |o--o{ outputs : "source of"
```

## documents

| Column | Type | Notes |
|---|---|---|
| id | integer, primary key | |
| source_uri | text, unique, nullable | Android content URI or iOS file URL. Empty for outputs and pure copies. |
| ios_bookmark | blob, nullable | Security-scoped bookmark |
| private_path | text, nullable | Relative path, because the iOS container path changes between installs |
| access | text | `persistent`, `private_copy` or `lost` |
| display_name | text | |
| name_key | text, indexed | Lower-case name for search and sorting |
| size_bytes | integer, nullable | |
| modified_at | integer, nullable | Many providers do not supply it |
| page_count | integer, nullable | Unknown until a locked file is unlocked |
| fingerprint | text, indexed, nullable | SHA-256, calculated in the background |
| thumbnail_key | text, nullable | File name in the thumbnail cache |
| added_at | integer | |
| last_opened_at | integer, indexed, nullable | |
| in_history | boolean | |
| favourited_at | integer, indexed, nullable | Empty means not a favourite |

At least one of `source_uri` and `private_path` must be set.

## reading_states

| Column | Type | Notes |
|---|---|---|
| document_id | integer, primary key, foreign key | Deleted with the document |
| page | integer | Starts at 1 |
| furthest_page | integer | Used for progress |
| zoom | real, nullable | Empty means the default |
| scroll_axis, fit_mode | text, nullable | Empty means the default |
| view_rotation | integer | 0, 90, 180 or 270 |
| updated_at | integer | |

Kept apart from `documents` because it is written often while reading. Writes are grouped and also flushed when the app goes to the background.

## bookmarks

| Column | Type | Notes |
|---|---|---|
| id | integer, primary key | |
| document_id | integer, foreign key | Deleted with the document |
| page | integer | Unique together with `document_id` |
| label | text, nullable | |
| created_at | integer | |

## outputs

Files made by the tools.

| Column | Type | Notes |
|---|---|---|
| id | integer, primary key | |
| source_document_id | integer, foreign key, nullable | Set to empty if the source is removed |
| private_path | text, unique | |
| display_name | text | |
| tool | text | |
| size_bytes, page_count, created_at | integer | |

## Rules

- **Remove from history** clears `in_history`. The row and private copy are deleted only when the document is not a favourite.
- **Remove favourite** clears `favourited_at`, with the same rule in reverse.
- **Clear history** applies the first rule to every row. It never touches original files or `outputs`.
- Passwords are never stored. The thumbnail of a locked document is not cached, and its card shows a lock icon.

## Settings

Simple preferences live in SharedPreferences: language, theme, scrolling, zoom, resume reading, keep awake, list or grid, and sorting.

## Migrations

`schemaVersion` starts at 1. Every change exports a schema snapshot, adds a step-by-step migration and a test that upgrades real data from each earlier version. A failed migration must not delete the database.
