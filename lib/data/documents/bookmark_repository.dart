import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/library_database.dart';

/// The pages the user marked in each document.
class BookmarkRepository {
  BookmarkRepository(this._db, {this._clock = DateTime.now});

  final LibraryDatabase _db;
  final DateTime Function() _clock;

  /// In page order.
  Stream<List<Bookmark>> watch(int documentId) =>
      (_db.select(_db.bookmarks)
            ..where((row) => row.documentId.equals(documentId))
            ..orderBy([(row) => OrderingTerm.asc(row.page)]))
          .watch();

  Future<int> count(int documentId) => _db.bookmarks
      .count(where: (row) => row.documentId.equals(documentId))
      .getSingle();

  /// Marks the page, or removes its mark. Returns what was removed, so that
  /// it can be put back.
  Future<Bookmark?> toggle(int documentId, int page) =>
      _db.transaction(() async {
        final known =
            await (_db.select(_db.bookmarks)..where(
                  (row) =>
                      row.documentId.equals(documentId) & row.page.equals(page),
                ))
                .getSingleOrNull();
        if (known != null) {
          await remove(known.id);
          return known;
        }
        await _db
            .into(_db.bookmarks)
            .insert(
              BookmarksCompanion.insert(
                documentId: documentId,
                page: page,
                createdAt: _clock(),
              ),
            );
        return null;
      });

  /// Puts a removed bookmark back, also when its page was marked again.
  Future<void> restore(Bookmark bookmark) => _db
      .into(_db.bookmarks)
      .insert(bookmark, mode: InsertMode.insertOrReplace);

  /// An empty name takes the name away.
  Future<void> rename(int id, String name) {
    final label = name.trim();
    return (_db.update(_db.bookmarks)..where((row) => row.id.equals(id))).write(
      BookmarksCompanion(label: Value(label.isEmpty ? null : label)),
    );
  }

  Future<void> remove(int id) =>
      (_db.delete(_db.bookmarks)..where((row) => row.id.equals(id))).go();
}

/// Overridden in `main` once the database is open.
final bookmarkRepositoryProvider = Provider<BookmarkRepository>(
  (ref) => throw UnimplementedError('bookmarkRepositoryProvider not set'),
);

/// The bookmarks of one document, in page order.
final bookmarksProvider = StreamProvider.autoDispose
    .family<List<Bookmark>, int>(
      (ref, documentId) =>
          ref.watch(bookmarkRepositoryProvider).watch(documentId),
    );
