import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizy_pdf/data/database/library_database.dart';
import 'package:nizy_pdf/data/documents/document_repository.dart';
import 'package:nizy_pdf/data/documents/document_summary.dart';

import 'package:nizy_pdf/data/pdf/pdf_engine.dart';
import 'package:nizy_pdf/data/tools/tool_runner.dart';

import 'fake_access.dart';

final threePages = File('test/fixtures/three-pages.pdf');
final lockedPdf = File('test/fixtures/locked.pdf');

/// Six pages with text, an outline and links.
final handbook = File('test/fixtures/handbook.pdf');

/// Two pages with a picture and no text.
final scan = File('test/fixtures/scan.pdf');

/// The handbook, with copying and printing forbidden.
final restricted = File('test/fixtures/restricted.pdf');

/// Four pages with pictures, form fields and links by name.
final letters = File('test/fixtures/letters.pdf');

/// A photo, and a grey picture with soft edges.
final photos = File('test/fixtures/photos.pdf');

/// A repository on real files and a real database, with other apps faked.
class TestLibrary {
  TestLibrary({int copyBudget = 1 << 30, int thumbnailLimit = 300})
    : folder = Directory.systemTemp.createTempSync('nizy') {
    documents = _create(copyBudget, thumbnailLimit);
    addTearDown(() async {
      await database.close();
      folder.deleteSync(recursive: true);
    });
  }

  final Directory folder;
  final access = FakeAccess();
  late LibraryDatabase database;
  late DocumentRepository documents;
  DateTime now = DateTime.now();

  Directory get copies => Directory('${folder.path}/copies');
  Directory get thumbnails => Directory('${folder.path}/thumbnails');
  Directory get working => Directory('${folder.path}/working');
  Directory get printing => Directory('${folder.path}/printing');
  List<String> namesIn(Directory directory) => directory.existsSync()
      ? directory.listSync().map((file) => file.uri.pathSegments.last).toList()
      : [];

  DocumentRepository _create(int copyBudget, int thumbnailLimit) {
    database = LibraryDatabase(
      DatabaseConnection(
        NativeDatabase(File('${folder.path}/library.sqlite')),
        closeStreamsSynchronously: true,
      ),
    );
    return DocumentRepository(
      database: database,
      access: access,
      copies: copies,
      thumbnails: thumbnails,
      printing: printing,
      copyBudget: copyBudget,
      thumbnailLimit: thumbnailLimit,
      clock: () => now,
    );
  }

  /// Fresh each time, as after a restart.
  ToolRunner get tools => ToolRunner(
    documents: documents,
    access: access,
    engine: PdfEngine(),
    working: working,
  );

  /// Closes everything and starts again on the same files.
  Future<void> restart() async {
    await database.close();
    now = now.add(const Duration(minutes: 1));
    documents = _create(1 << 30, 300);
  }

  /// A file of another app. Files with the same [content] are the same bytes.
  FakeFile addFile(
    String uri, {
    String? name,
    String? content,
    bool persistent = true,
    bool stream = false,
    bool canRename = false,
  }) {
    final file = File('${folder.path}/original-${access.files.length}');
    if (content == null) {
      threePages.copySync(file.path);
    } else {
      file.writeAsStringSync(content);
    }
    return access.files[uri] = FakeFile(
      file,
      name ?? uri.split('/').last,
      persistent: persistent,
      stream: stream,
      canRename: canRename,
    );
  }

  /// What the reader does, without a PDF engine.
  Future<int> openLikeReader(String uri) async {
    now = now.add(const Duration(seconds: 1));
    final id = await documents.resolve(uri);
    final source = await documents.open(id);
    await documents.markOpened(
      id,
      pageCount: 3,
      locked: false,
      sizeBytes: source.size,
    );
    source.close();
    await documents.keepCopy(id);
    return id;
  }

  Future<List<DocumentSummary>> list() => documents.watch().first;
  Future<DocumentSummary> only() async => (await list()).single;
}
