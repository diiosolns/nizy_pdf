import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizy_pdf/data/database/library_database.dart';

import '../drift/library/generated/schema.dart';
import '../drift/library/generated/schema_v1.dart' as v1;
import '../drift/library/generated/schema_v2.dart' as v2;
import '../drift/library/generated/schema_v3.dart' as v3;
import '../drift/library/generated/schema_v4.dart' as v4;

const _document = v1.DocumentsData(
  id: 7,
  sourceUri: 'content://files/a.pdf',
  access: 'persistent',
  displayName: 'a.pdf',
  sizeBytes: 1200,
  pageCount: 9,
  locked: 0,
  missing: 0,
  addedAt: 1000,
  lastOpenedAt: 2000,
  inHistory: 1,
  favouritedAt: 3000,
);

void main() {
  final verifier = SchemaVerifier(GeneratedHelper());

  /// The document and its reading state survived, and nothing else appeared.
  Future<void> validate(
    v4.DatabaseAtV4 database,
    v4.ReadingStatesData reading,
  ) async {
    final kept = await database.select(database.documents).getSingle();
    expect(kept.toJson(), _document.toJson());
    expect(await database.select(database.readingStates).getSingle(), reading);
    expect(await database.select(database.bookmarks).get(), isEmpty);
    expect(await database.select(database.outputs).get(), isEmpty);
  }

  test('version 1 becomes version 4 and keeps its data', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 4,
      createOld: v1.DatabaseAtV1.new,
      createNew: v4.DatabaseAtV4.new,
      openTestedDatabase: LibraryDatabase.new,
      createItems: (batch, old) {
        batch
          ..insert(old.documents, _document)
          ..insert(
            old.readingStates,
            const v1.ReadingStatesData(documentId: 7, page: 4, updatedAt: 2500),
          );
      },
      validateItems: (database) => validate(
        database,
        const v4.ReadingStatesData(
          documentId: 7,
          page: 4,
          turns: 0,
          updatedAt: 2500,
        ),
      ),
    );
  });

  test('version 2 becomes version 4 and keeps its data', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 2,
      newVersion: 4,
      createOld: v2.DatabaseAtV2.new,
      createNew: v4.DatabaseAtV4.new,
      openTestedDatabase: LibraryDatabase.new,
      createItems: (batch, old) {
        batch
          ..insert(old.documents, v2.DocumentsData.fromJson(_document.toJson()))
          ..insert(
            old.readingStates,
            const v2.ReadingStatesData(
              documentId: 7,
              page: 4,
              scrolling: 'horizontal',
              fit: 'page',
              turns: 1,
              updatedAt: 2500,
            ),
          );
      },
      validateItems: (database) => validate(
        database,
        const v4.ReadingStatesData(
          documentId: 7,
          page: 4,
          scrolling: 'horizontal',
          fit: 'page',
          turns: 1,
          updatedAt: 2500,
        ),
      ),
    );
  });

  test('version 3 becomes version 4 and keeps bookmarks', () async {
    const bookmark = v3.BookmarksData(
      id: 1,
      documentId: 7,
      page: 5,
      label: 'Rent',
      createdAt: 2600,
    );
    await verifier.testWithDataIntegrity(
      oldVersion: 3,
      newVersion: 4,
      createOld: v3.DatabaseAtV3.new,
      createNew: v4.DatabaseAtV4.new,
      openTestedDatabase: LibraryDatabase.new,
      createItems: (batch, old) {
        batch
          ..insert(old.documents, v3.DocumentsData.fromJson(_document.toJson()))
          ..insert(old.bookmarks, bookmark);
      },
      validateItems: (database) async {
        final document = await database.select(database.documents).getSingle();
        expect(document.toJson(), _document.toJson());
        final kept = await database.select(database.bookmarks).getSingle();
        expect(kept.toJson(), bookmark.toJson());
        expect(await database.select(database.outputs).get(), isEmpty);
      },
    );
  });
}
