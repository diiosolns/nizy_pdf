import 'package:flutter_test/flutter_test.dart';
import 'package:nizy_pdf/data/database/library_database.dart';
import 'package:nizy_pdf/data/documents/bookmark_repository.dart';

import '../support/library.dart';

void main() {
  late TestLibrary library;
  late BookmarkRepository bookmarks;
  late int id;

  setUp(() async {
    library = TestLibrary()..addFile('content://files/a.pdf');
    id = await library.openLikeReader('content://files/a.pdf');
    bookmarks = BookmarkRepository(library.database);
  });

  Future<List<Bookmark>> list() => bookmarks.watch(id).first;
  Future<List<(int, String?)>> pages() async => [
    for (final bookmark in await list()) (bookmark.page, bookmark.label),
  ];

  test(
    'a page is marked once, in page order, and a second tap ends it',
    () async {
      for (final page in [3, 1, 2]) {
        expect(await bookmarks.toggle(id, page), isNull);
      }
      expect(await pages(), [(1, null), (2, null), (3, null)]);
      expect((await bookmarks.toggle(id, 2))!.page, 2);
      expect(await pages(), [(1, null), (3, null)]);
      expect(await bookmarks.count(id), 2);
    },
  );

  test('a name is trimmed, and an empty one takes it away', () async {
    await bookmarks.toggle(id, 2);
    final mark = (await list()).single;
    await bookmarks.rename(mark.id, '  Rent ');
    expect(await pages(), [(2, 'Rent')]);
    await bookmarks.rename(mark.id, '  ');
    expect(await pages(), [(2, null)]);
  });

  test('undo brings the name back, also when marked again', () async {
    await bookmarks.toggle(id, 2);
    await bookmarks.rename((await list()).single.id, 'Rent');
    final removed = await bookmarks.toggle(id, 2);
    await bookmarks.toggle(id, 2);
    await bookmarks.restore(removed!);
    expect(await pages(), [(2, 'Rent')]);
  });

  test('stay after a restart, and go with their document', () async {
    await bookmarks.toggle(id, 2);
    await library.restart();
    bookmarks = BookmarkRepository(library.database);
    expect(await pages(), [(2, null)]);
    await library.documents.removeFromHistory(id);
    expect(await pages(), isEmpty);
  });
}
