import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizy_pdf/data/database/library_database.dart';

import '../drift/library/generated/schema.dart';
import '../drift/library/generated/schema_v1.dart' as v1;
import '../drift/library/generated/schema_v2.dart' as v2;

void main() {
  final verifier = SchemaVerifier(GeneratedHelper());

  test('version 1 becomes version 2 and keeps its data', () async {
    const document = v1.DocumentsData(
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
    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: LibraryDatabase.new,
      createItems: (batch, old) {
        batch
          ..insert(old.documents, document)
          ..insert(
            old.readingStates,
            const v1.ReadingStatesData(documentId: 7, page: 4, updatedAt: 2500),
          );
      },
      validateItems: (database) async {
        final kept = await database.select(database.documents).getSingle();
        expect(kept.toJson(), document.toJson());
        expect(
          await database.select(database.readingStates).getSingle(),
          const v2.ReadingStatesData(
            documentId: 7,
            page: 4,
            turns: 0,
            updatedAt: 2500,
          ),
        );
      },
    );
  });
}
