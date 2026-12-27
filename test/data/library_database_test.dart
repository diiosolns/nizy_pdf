import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizy_pdf/data/database/library_database.dart';

import '../drift/library/generated/schema.dart';

void main() {
  // Fails when a table changes without a new schema version and snapshot.
  test('a new database matches the newest saved schema', () async {
    final database = LibraryDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await database.customSelect('SELECT 1').get();
    await database.validateDatabaseSchema();
    expect(GeneratedHelper.versions.last, database.schemaVersion);
    final schema = await SchemaVerifier(GeneratedHelper())
        .schemaAt(database.schemaVersion);
    final stored = LibraryDatabase(schema.newConnection());
    addTearDown(stored.close);
    await SchemaVerifier(GeneratedHelper())
        .migrateAndValidate(stored, database.schemaVersion);
  });

  test('reading positions go with their document', () async {
    final database = LibraryDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final id = await database
        .into(database.documents)
        .insert(
          DocumentsCompanion.insert(
            access: DocumentAccessKind.persistent,
            displayName: 'a.pdf',
            addedAt: DateTime(2026),
          ),
        );
    await database
        .into(database.readingStates)
        .insert(
          ReadingStatesCompanion.insert(page: 2, updatedAt: DateTime(2026)),
        );
    expect(id, 1);
    await database.delete(database.documents).go();
    expect(await database.select(database.readingStates).get(), isEmpty);
  });
}
