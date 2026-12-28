import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nizy_pdf/data/documents/bookmark_repository.dart';
import 'package:nizy_pdf/data/documents/document_failure.dart';
import 'package:nizy_pdf/data/tools/pdf_tool.dart';

import '../support/library.dart';

const _uri = 'content://files/a.pdf';

Matcher _fails(DocumentProblem problem) => throwsA(
  isA<DocumentFailure>().having((f) => f.problem, 'problem', problem),
);

void main() {
  late TestLibrary library;
  setUp(() => library = TestLibrary());

  Future<void> favourite(int id) => library.documents.setFavourite(id, true);

  group('opening', () {
    test('a file is listed only after it opened', () async {
      library.addFile(_uri);
      final id = await library.documents.resolve(_uri);
      expect(await library.list(), isEmpty);
      await library.openLikeReader(_uri);
      final document = await library.only();
      expect(document.id, id);
      expect(document.name, 'a.pdf');
      expect(document.pageCount, 3);
      expect(document.sizeBytes, threePages.lengthSync());
    });

    test('a lasting file is read in place, also after a restart', () async {
      library.addFile(_uri);
      final id = await library.openLikeReader(_uri);
      await library.restart();
      (await library.documents.open(id)).close();
      expect(library.namesIn(library.copies), isEmpty);
    });

    test('a borrowed file still opens after the lender closed it', () async {
      library.addFile(_uri, content: 'letter', persistent: false);
      final id = await library.openLikeReader(_uri);
      library.access.files.clear();
      await library.restart();
      await library.documents.refreshAvailability();
      final source = await library.documents.open(id);
      expect(source.size, 'letter'.length);
      final document = await library.only();
      expect(document.isPrivateCopy, isTrue);
      expect(document.isAvailable, isTrue);
    });

    test('a stream is copied before reading', () async {
      library.addFile(_uri, content: 'cloud', stream: true);
      final id = await library.documents.resolve(_uri);
      final source = await library.documents.open(id);
      expect(source.size, 'cloud'.length);
      expect(library.namesIn(library.copies), hasLength(1));
    });

    test('a changed cloud file is copied again when picked again', () async {
      final file = library.addFile(_uri, content: 'old', stream: true);
      final id = await library.openLikeReader(_uri);
      file.file.writeAsStringSync('newer');
      expect(await library.openLikeReader(_uri), id);
      expect(library.namesIn(library.copies), hasLength(1));
      expect((await library.only()).sizeBytes, 'newer'.length);
    });

    test('a full phone leaves no half copy, and the file is kept', () async {
      library.addFile(_uri, content: 'big', persistent: false);
      final id = await library.documents.resolve(_uri);
      await library.documents.markOpened(
        id,
        pageCount: 1,
        locked: false,
        sizeBytes: 3,
      );
      library.access.storageFull = true;
      await expectLater(
        library.documents.keepCopy(id),
        _fails(DocumentProblem.lowStorage),
      );
      expect(library.namesIn(library.copies), isEmpty);
      expect((await library.only()).isAvailable, isTrue);
    });
  });

  group('the same file again', () {
    test('by address', () async {
      library.addFile(_uri);
      final id = await library.openLikeReader(_uri);
      expect(await library.openLikeReader(_uri), id);
      expect(await library.list(), hasLength(1));
    });

    test('sent twice by a messaging app', () async {
      for (final uri in ['content://chat/1', 'content://chat/2']) {
        library.addFile(uri, content: 'same', persistent: false);
        await library.openLikeReader(uri);
      }
      expect(await library.list(), hasLength(1));
      expect(library.namesIn(library.copies), hasLength(1));
    });

    test('sent twice as a stream', () async {
      for (final uri in ['content://chat/1', 'content://chat/2']) {
        library.addFile(uri, content: 'same', persistent: false, stream: true);
        await library.openLikeReader(uri);
      }
      expect(await library.list(), hasLength(1));
      expect(library.namesIn(library.copies), hasLength(1));
    });

    test('a lasting original replaces the copy and keeps the page', () async {
      library
        ..addFile('content://chat/1', content: 'same', persistent: false)
        ..addFile(_uri, content: 'same');
      final id = await library.openLikeReader('content://chat/1');
      await library.documents.savePage(id, 2);
      expect(await library.openLikeReader(_uri), id);
      final document = await library.only();
      expect(document.isPrivateCopy, isFalse);
      expect(document.currentPage, 2);
      expect(library.namesIn(library.copies), isEmpty);
    });

    test('same size but other contents are two documents', () async {
      library
        ..addFile('content://chat/1', content: 'one', persistent: false)
        ..addFile('content://chat/2', content: 'two', persistent: false);
      await library.openLikeReader('content://chat/1');
      await library.openLikeReader('content://chat/2');
      expect(await library.list(), hasLength(2));
    });

    test('two originals with different names stay two documents', () async {
      library
        ..addFile('content://files/a.pdf')
        ..addFile('content://files/b.pdf');
      await library.openLikeReader('content://files/a.pdf');
      await library.openLikeReader('content://files/b.pdf');
      expect(await library.list(), hasLength(2));
    });
  });

  group('missing files', () {
    test('are marked, and unmarked when they return', () async {
      final file = library.addFile(_uri)..revoked = false;
      final id = await library.openLikeReader(_uri);
      file.revoked = true;
      await library.documents.refreshAvailability();
      expect((await library.only()).isAvailable, isFalse);
      await expectLater(
        library.documents.open(id),
        _fails(DocumentProblem.accessLost),
      );
      file.revoked = false;
      await library.documents.refreshAvailability();
      expect((await library.only()).isAvailable, isTrue);
    });

    test('are marked together, so that lists change once', () async {
      for (final name in ['a', 'b', 'c']) {
        library.addFile('content://files/$name.pdf', content: name);
        await library.openLikeReader('content://files/$name.pdf');
      }
      final missing = <int>[];
      final watching = library.documents.watch().listen(
        (list) => missing.add(list.where((row) => !row.isAvailable).length),
      );
      addTearDown(watching.cancel);
      await pumpEventQueue();
      library.access.files
        ..remove('content://files/a.pdf')
        ..remove('content://files/b.pdf');
      await library.documents.refreshAvailability();
      await pumpEventQueue();
      expect(missing, [0, 2]);
    });

    test('are marked when opening finds out first', () async {
      library.addFile(_uri);
      final id = await library.openLikeReader(_uri);
      library.access.files.clear();
      await expectLater(
        library.documents.open(id),
        _fails(DocumentProblem.notFound),
      );
      expect((await library.only()).isAvailable, isFalse);
    });

    test('keep their page when found again', () async {
      library.addFile(_uri);
      final id = await library.openLikeReader(_uri);
      await library.documents.savePage(id, 3);
      library.access.files.clear();
      library.addFile('content://files/moved.pdf');
      await library.documents.relink(id, 'content://files/moved.pdf');
      final document = await library.only();
      expect(document.name, 'moved.pdf');
      expect(document.currentPage, 3);
      expect(document.isAvailable, isTrue);
      expect(library.access.released, [_uri]);
    });

    test('found again as a listed document leave one entry', () async {
      library
        ..addFile(_uri, content: 'one')
        ..addFile('content://files/b.pdf', content: 'other');
      final id = await library.openLikeReader(_uri);
      final other = await library.openLikeReader('content://files/b.pdf');
      library.access.files.remove(_uri);
      final left = await library.documents.relink(id, 'content://files/b.pdf');
      expect(left, other);
      expect((await library.only()).id, other);
    });

    test('hand over their star, page and bookmarks', () async {
      library
        ..addFile(_uri, content: 'one')
        ..addFile('content://files/b.pdf', content: 'other');
      final id = await library.openLikeReader(_uri);
      final other = await library.openLikeReader('content://files/b.pdf');
      final bookmarks = BookmarkRepository(library.database);
      await favourite(id);
      await library.documents.savePage(id, 3);
      await bookmarks.toggle(id, 1);
      await bookmarks.toggle(id, 2);
      await bookmarks.toggle(other, 2);
      final own = (await bookmarks.watch(other).first).single;
      await bookmarks.rename(own.id, 'Mine');
      library.access.files.remove(_uri);
      await library.documents.relink(id, 'content://files/b.pdf');
      final document = await library.only();
      expect(document.isFavourite, isTrue);
      expect(document.currentPage, 3);
      final kept = await bookmarks.watch(other).first;
      expect(
        [for (final mark in kept) (mark.page, mark.label)],
        [(1, null), (2, 'Mine')],
      );
    });
  });

  group('a star', () {
    test('stays after a restart, and can be taken away', () async {
      library.addFile(_uri);
      final id = await library.openLikeReader(_uri);
      await favourite(id);
      await library.restart();
      expect((await library.only()).isFavourite, isTrue);
      await library.documents.setFavourite(id, false);
      final document = await library.only();
      expect(document.isFavourite, isFalse);
      expect(document.inHistory, isTrue);
    });

    test('taken from a document outside history forgets it', () async {
      final file = library.addFile(_uri, persistent: false);
      final id = await library.openLikeReader(_uri);
      await favourite(id);
      await library.documents.removeFromHistory(id);
      await library.documents.setFavourite(id, false);
      expect(await library.list(), isEmpty);
      expect(library.namesIn(library.copies), isEmpty);
      expect(file.file.existsSync(), isTrue);
    });
  });

  group('removing', () {
    test('never touches the original', () async {
      final file = library.addFile(_uri);
      final before = file.file.readAsBytesSync();
      final id = await library.openLikeReader(_uri);
      await library.documents.removeFromHistory(id);
      expect(await library.list(), isEmpty);
      expect(file.file.readAsBytesSync(), before);
      expect(library.access.released, [_uri]);
    });

    test('deletes the copy the app made', () async {
      library.addFile(_uri, persistent: false);
      final id = await library.openLikeReader(_uri);
      await library.documents.removeFromHistory(id);
      expect(library.namesIn(library.copies), isEmpty);
      expect(library.access.files[_uri]!.file.existsSync(), isTrue);
    });

    test('from history keeps a favourite and its copy', () async {
      library.addFile(_uri, persistent: false);
      final id = await library.openLikeReader(_uri);
      await favourite(id);
      await library.documents.removeFromHistory(id);
      expect((await library.only()).inHistory, isFalse);
      expect(library.namesIn(library.copies), hasLength(1));
    });

    test('the whole history keeps favourites and files made here', () async {
      final original = library.addFile(_uri);
      library
        ..addFile('content://chat/b.pdf', content: 'b', persistent: false)
        ..addFile('content://files/c.pdf', content: 'cc');
      final gone = await library.openLikeReader(_uri);
      await library.documents.saveThumbnail(gone, Uint8List(10));
      await library.openLikeReader('content://chat/b.pdf');
      final star = await library.openLikeReader('content://files/c.pdf');
      await favourite(star);
      final made = File('${library.folder.path}/made.pdf')
        ..writeAsStringSync('made');
      final output = (await library.documents.addOutputs(PdfTool.merge, [
        (path: made.path, name: 'Made.pdf', pageCount: 1),
      ])).single;
      await library.documents.markOpened(
        output,
        pageCount: 1,
        locked: false,
        sizeBytes: 4,
      );

      expect(await library.documents.historyLosses(), (
        copies: 1,
        bookmarks: 0,
      ));
      await library.documents.clearHistory();
      final left = await library.only();
      expect((left.id, left.inHistory), (star, false));
      expect(await library.documents.watchOutputs().first, hasLength(1));
      // Only the file made here is left in the app.
      expect(library.namesIn(library.copies), hasLength(1));
      expect(library.namesIn(library.thumbnails), isEmpty);
      expect(library.access.released, [_uri]);
      expect(original.file.existsSync(), isTrue);
    });

    test('a late page save does not fail', () async {
      library.addFile(_uri);
      final id = await library.openLikeReader(_uri);
      await library.documents.removeFromHistory(id);
      await library.documents.savePage(id, 2);
    });
  });

  group('renaming', () {
    test('changes the original when the provider allows it', () async {
      library.addFile(_uri, canRename: true);
      final id = await library.openLikeReader(_uri);
      expect(await library.documents.canRename(id), isTrue);
      await library.documents.rename(id, 'b.pdf');
      expect((await library.only()).name, 'b.pdf');
      (await library.documents.open(id)).close();
    });

    test('is not offered when the provider forbids it', () async {
      library.addFile(_uri);
      final id = await library.openLikeReader(_uri);
      expect(await library.documents.canRename(id), isFalse);
    });

    test('changes only the entry of a copy', () async {
      library.addFile(_uri, persistent: false);
      final id = await library.openLikeReader(_uri);
      expect(await library.documents.canRename(id), isTrue);
      await library.documents.rename(id, 'mine.pdf');
      expect((await library.only()).name, 'mine.pdf');
      expect(library.access.files[_uri]!.name, 'a.pdf');
      await library.documents.share(id);
      expect(library.access.shared, ['copy as mine.pdf']);
    });
  });

  group('limits', () {
    test('old copies make room, marked and new ones stay', () async {
      library = TestLibrary(copyBudget: 25);
      final ids = <int>[];
      for (var i = 0; i < 5; i++) {
        final uri = 'content://chat/$i';
        library.addFile(uri, content: 'ten bytes$i', persistent: false);
        ids.add(await library.openLikeReader(uri));
        if (i == 0) await favourite(ids.first);
        if (i == 1) {
          await BookmarkRepository(library.database).toggle(ids[1], 1);
        }
      }
      final left = (await library.list()).map((document) => document.id);
      expect(left, unorderedEquals([ids[0], ids[1], ids[3], ids[4]]));
      expect(library.namesIn(library.copies), hasLength(4));
    });

    test('thumbnails of the oldest documents go first', () async {
      library = TestLibrary(thumbnailLimit: 2);
      final png = Uint8List.fromList(utf8.encode('png'));
      for (var i = 0; i < 3; i++) {
        final uri = 'content://files/$i';
        library.addFile(uri, content: '$i' * (i + 1));
        final id = await library.openLikeReader(uri);
        await library.documents.saveThumbnail(id, png);
      }
      expect(library.namesIn(library.thumbnails), hasLength(2));
      final oldest = (await library.list()).firstWhere((d) => d.name == '0');
      expect(oldest.thumbnailPath, isNull);
    });

    test('a start removes what an interrupted run left', () async {
      library.addFile(_uri, persistent: false);
      final id = await library.openLikeReader(_uri);
      library.addFile('content://files/broken.pdf', content: 'broken');
      await library.documents.resolve('content://files/broken.pdf');
      File('${library.copies.path}/stray.pdf').writeAsStringSync('half');
      await library.restart();
      await library.documents.cleanUp();
      final rows = await library.database
          .select(library.database.documents)
          .get();
      expect(rows.single.id, id);
      expect(library.namesIn(library.copies), [rows.single.privateFile]);
    });
  });

  group('printing', () {
    test('uses the original, or the private copy', () async {
      library.addFile(_uri, content: 'lasting');
      library.addFile(
        'content://chat/b.pdf',
        content: 'lent',
        persistent: false,
      );
      final lasting = await library.openLikeReader(_uri);
      final lent = await library.openLikeReader('content://chat/b.pdf');
      await library.documents.print(lasting, pageCount: 3);
      await library.documents.print(lent, pageCount: 3);
      expect(library.access.printed.map((job) => utf8.decode(job.bytes)), [
        'lasting',
        'lent',
      ]);
    });

    test('an unlocked copy is gone afterwards, also after a problem', () async {
      library.addFile(_uri);
      final id = await library.openLikeReader(_uri);
      Future<void> print() => library.documents.print(
        id,
        pageCount: 3,
        writeUnlocked: (path) => File(path).writeAsString('unlocked'),
      );
      await print();
      expect(utf8.decode(library.access.printed.single.bytes), 'unlocked');
      expect(library.namesIn(library.printing), isEmpty);
      library.access.canPrint = false;
      await expectLater(print(), _fails(DocumentProblem.cannotPrint));
      expect(library.namesIn(library.printing), isEmpty);
    });

    test('a copy left by a closed app is deleted at the start', () async {
      library.printing.createSync(recursive: true);
      File('${library.printing.path}/left.pdf').writeAsStringSync('unlocked');
      library.now = library.now.add(const Duration(minutes: 1));
      await library.restart();
      await library.documents.cleanUp();
      expect(library.namesIn(library.printing), isEmpty);
    });
  });

  group('files made by a tool', () {
    Future<int> make(String name, {String content = 'made'}) async {
      final file = File('${library.folder.path}/finished.pdf')
        ..writeAsStringSync(content);
      final ids = await library.documents.addOutputs(PdfTool.extract, [
        (path: file.path, name: name, pageCount: 2),
      ]);
      return ids.single;
    }

    Future<List<String>> names() async => [
      for (final output in await library.documents.watchOutputs().first)
        output.document.name,
    ];

    test('are listed newest first, and not in Recent', () async {
      await make('a.pdf');
      await make('b.pdf');
      expect(await names(), ['b.pdf', 'a.pdf']);
      expect(await library.list(), isEmpty);
      final output = (await library.documents.watchOutputs().first).first;
      expect(output.tool, PdfTool.extract);
      expect(output.document.isGenerated, isTrue);
      expect(output.document.pageCount, 2);
    });

    test('get a number when the name is taken', () async {
      for (var i = 0; i < 3; i++) {
        await make('a.pdf');
      }
      expect(await names(), ['a (3).pdf', 'a (2).pdf', 'a.pdf']);
    });

    test(
      'stay after a restart, leaving history, and losing the star',
      () async {
        final id = await make('a.pdf');
        await library.documents.markOpened(
          id,
          pageCount: 2,
          locked: false,
          sizeBytes: 4,
        );
        await library.documents.setFavourite(id, true);
        expect(await library.list(), hasLength(1));
        await library.documents.removeFromHistory(id);
        await library.documents.setFavourite(id, false);
        await library.restart();
        await library.documents.cleanUp();
        expect(await library.list(), isEmpty);
        expect(await names(), ['a.pdf']);
        final source = await library.documents.open(id);
        expect(source.size, 4);
        source.close();
      },
    );

    test('are never removed to make space for copies', () async {
      library = TestLibrary(copyBudget: 1);
      await make('a.pdf');
      for (final name in ['b.pdf', 'c.pdf']) {
        library.addFile(
          'content://files/$name',
          persistent: false,
          content: name,
        );
        await library.openLikeReader('content://files/$name');
      }
      expect(await names(), ['a.pdf']);
      expect(library.namesIn(library.copies), hasLength(2));
    });

    test('stay separate from a saved copy that is opened later', () async {
      final id = await make('a.pdf');
      await library.documents.markOpened(
        id,
        pageCount: 2,
        locked: false,
        sizeBytes: 4,
      );
      expect(await library.documents.saveToPhone(id), isTrue);
      expect(library.access.saved.keys, ['a.pdf']);
      library.addFile('content://files/a.pdf', content: 'made');
      final opened = await library.openLikeReader('content://files/a.pdf');
      expect(opened, isNot(id));
      expect(await names(), ['a.pdf']);
      expect(library.namesIn(library.copies), hasLength(1));
    });

    test('are deleted with their file only when asked', () async {
      final id = await make('a.pdf');
      library.addFile('content://files/b.pdf', persistent: false);
      final other = await library.openLikeReader('content://files/b.pdf');
      await library.documents.deleteOutput(other);
      expect(await library.list(), hasLength(1));
      await library.documents.deleteOutput(id);
      expect(await names(), isEmpty);
      expect(library.namesIn(library.copies), hasLength(1));
    });

    test('are all kept or none', () async {
      final file = File('${library.folder.path}/one.pdf')
        ..writeAsStringSync('one');
      await expectLater(
        library.documents.addOutputs(PdfTool.split, [
          (path: file.path, name: 'one.pdf', pageCount: 1),
          (path: '${library.folder.path}/no.pdf', name: 'no', pageCount: 1),
        ]),
        throwsA(isA<FileSystemException>()),
      );
      expect(await names(), isEmpty);
      expect(library.namesIn(library.copies), isEmpty);
    });
  });
}
