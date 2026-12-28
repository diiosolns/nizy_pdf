import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../documents/reading_view.dart';
import '../tools/pdf_tool.dart';
import 'library_database.steps.dart';
part 'library_database.g.dart';

/// How the app can reach a document.
enum DocumentAccessKind {
  /// The original can be opened again after a restart.
  persistent,

  /// Another app lent the file for a moment and no copy exists yet.
  temporary,

  /// The app keeps its own copy.
  privateCopy,

  /// Made by a tool and kept in the app until the user deletes it.
  generated,
}

/// Stores times as UTC milliseconds.
class _UtcMillis extends TypeConverter<DateTime, int> {
  const _UtcMillis();

  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMillisecondsSinceEpoch(fromDb, isUtc: true);

  @override
  int toSql(DateTime value) => value.millisecondsSinceEpoch;
}

@DataClassName('DocumentRecord')
@TableIndex(name: 'documents_size', columns: {#sizeBytes})
class Documents extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Android content URI or iOS file URL.
  TextColumn get sourceUri => text().nullable().unique()();

  /// iOS security-scoped bookmark.
  BlobColumn get bookmark => blob().nullable()();

  /// File name of the app's own copy. Never a full path, because the iOS
  /// container moves between installs.
  TextColumn get privateFile => text().nullable()();

  TextColumn get access => textEnum<DocumentAccessKind>()();
  TextColumn get displayName => text()();
  IntColumn get sizeBytes => integer().nullable()();
  IntColumn get modifiedAt => integer().map(const _UtcMillis()).nullable()();
  IntColumn get pageCount => integer().nullable()();

  /// Opening it needs a password.
  BoolColumn get locked => boolean().withDefault(const Constant(false))();

  /// SHA-256. Calculated only when two files might be the same.
  TextColumn get fingerprint => text().nullable()();
  TextColumn get thumbnailFile => text().nullable()();

  /// The file could not be found the last time the app looked.
  BoolColumn get missing => boolean().withDefault(const Constant(false))();

  IntColumn get addedAt => integer().map(const _UtcMillis())();
  IntColumn get lastOpenedAt => integer().map(const _UtcMillis()).nullable()();
  BoolColumn get inHistory => boolean().withDefault(const Constant(false))();
  IntColumn get favouritedAt => integer().map(const _UtcMillis()).nullable()();
}

/// Kept apart from [Documents] because it changes while reading.
@DataClassName('ReadingState')
class ReadingStates extends Table {
  IntColumn get documentId =>
      integer().references(Documents, #id, onDelete: KeyAction.cascade)();

  /// Counted from 1.
  IntColumn get page => integer()();

  /// Empty until the reader chooses, so that a default can still change.
  TextColumn get scrolling => textEnum<PageScrolling>().nullable()();
  TextColumn get fit => textEnum<PageFit>().nullable()();

  /// Quarter turns to the right. Only the view turns, never the file.
  IntColumn get turns => integer().withDefault(const Constant(0))();
  IntColumn get updatedAt => integer().map(const _UtcMillis())();

  @override
  Set<Column> get primaryKey => {documentId};
}

/// Pages the user marked.
class Bookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get documentId =>
      integer().references(Documents, #id, onDelete: KeyAction.cascade)();

  /// Counted from 1.
  IntColumn get page => integer()();

  /// Empty until the user gives it a name.
  TextColumn get label => text().nullable()();
  IntColumn get createdAt => integer().map(const _UtcMillis())();

  @override
  List<Set<Column>> get uniqueKeys => [
    {documentId, page},
  ];
}

/// Files made by the tools. Each is a document as well, so that it can be read,
/// marked and shared like any other.
@DataClassName('OutputRecord')
class Outputs extends Table {
  IntColumn get documentId =>
      integer().references(Documents, #id, onDelete: KeyAction.cascade)();
  TextColumn get tool => textEnum<PdfTool>()();
  IntColumn get createdAt => integer().map(const _UtcMillis())();

  @override
  Set<Column> get primaryKey => {documentId};
}

@DriftDatabase(tables: [Documents, ReadingStates, Bookmarks, Outputs])
class LibraryDatabase extends _$LibraryDatabase {
  LibraryDatabase(super.executor);

  /// Runs SQLite away from the UI thread.
  LibraryDatabase.file(File file)
    : super(NativeDatabase.createInBackground(file));

  @override
  int get schemaVersion => 4;

  // See "Migrations" in docs/DATABASE_DESIGN.md.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        final states = schema.readingStates;
        await m.addColumn(states, states.scrolling);
        await m.addColumn(states, states.fit);
        await m.addColumn(states, states.turns);
      },
      from2To3: (m, schema) => m.createTable(schema.bookmarks),
      from3To4: (m, schema) => m.createTable(schema.outputs),
    ),
    beforeOpen: (details) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
