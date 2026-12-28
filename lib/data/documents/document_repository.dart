import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../database/library_database.dart';
import '../tools/pdf_tool.dart';
import 'document_access.dart';
import 'document_failure.dart';
import 'document_source.dart';
import 'document_summary.dart';
import 'reading_view.dart';

/// Every document the app knows, where it is, and what is kept about it.
///
/// Nothing here changes or deletes an original, except [rename], which the
/// user asks for by name.
class DocumentRepository {
  DocumentRepository({
    required LibraryDatabase database,
    required this._access,
    required this.copies,
    required this.thumbnails,
    required this.printing,
    this.copyBudget = 500 * 1000 * 1000,
    this.thumbnailLimit = 300,
    DateTime Function() clock = DateTime.now,
  }) : _db = database,
       _clock = clock,
       _started = clock();

  final LibraryDatabase _db;
  final DocumentAccess _access;
  final DateTime Function() _clock;
  final DateTime _started;

  /// Holds the app's own copies of borrowed files.
  final Directory copies;
  final Directory thumbnails;

  /// Holds an unlocked copy of a locked document while it prints.
  final Directory printing;

  /// Bytes. When copies need more, the ones opened longest ago go first.
  final int copyBudget;
  final int thumbnailLimit;

  /// Recent and favourite documents, in no particular order.
  Stream<List<DocumentSummary>> watch() {
    final query = _db.select(_db.documents).join([
      leftOuterJoin(
        _db.readingStates,
        _db.readingStates.documentId.equalsExp(_db.documents.id),
      ),
    ])..where(_listed(_db.documents));
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          _summary(
            row.readTable(_db.documents),
            row.readTableOrNull(_db.readingStates),
          ),
      ],
    );
  }

  Future<DocumentRecord> record(int id) => _byId(id).getSingle();

  /// Where the reader stopped and how to show the document: [standard], except
  /// for what the user chose for this one.
  Future<({int page, ReadingView view})> reading(
    int id, {
    ReadingView standard = const ReadingView(),
  }) async {
    final state = await (_db.select(
      _db.readingStates,
    )..where((row) => row.documentId.equals(id))).getSingleOrNull();
    return (
      page: state?.page ?? 1,
      view: standard.copyWith(
        scrolling: state?.scrolling,
        fit: state?.fit,
        turns: state?.turns,
      ),
    );
  }

  // Opening

  /// The entry for a file from the picker or another app. Finds the existing
  /// entry when the same file was opened before. A new entry stays out of the
  /// lists until [markOpened].
  Future<int> resolve(String uri) async {
    final details = await _access.describe(DocumentLocation(uri));
    final known = await _byUri(details.location.uri);
    if (known != null) {
      await _refresh(known, details);
      return known.id;
    }

    final match = await _findSameContent(details);
    if (match.record case final same?) {
      if (match.copy != null) await _deleteFile(copies, match.copy);
      if (details.persistent) {
        if (same.access != DocumentAccessKind.persistent || same.missing) {
          await _adopt(same, details);
        } else {
          await _releaseQuietly(details.location);
        }
      }
      return same.id;
    }

    return _db
        .into(_db.documents)
        .insert(
          DocumentsCompanion.insert(
            sourceUri: Value(
              match.copy == null || details.persistent
                  ? details.location.uri
                  : null,
            ),
            bookmark: Value(details.location.bookmark),
            privateFile: Value(match.copy),
            access: match.copy != null
                ? DocumentAccessKind.privateCopy
                : _kind(details),
            displayName: details.name,
            sizeBytes: Value(details.sizeBytes),
            modifiedAt: Value(details.modified),
            fingerprint: Value(match.fingerprint),
            addedAt: _clock(),
          ),
        );
  }

  /// Opens the document for reading. Copies it first when it is a stream.
  Future<DocumentSource> open(int id) async {
    final document = await record(id);
    try {
      final source = await _openRecord(document);
      if (source != null) {
        if (document.missing) await _setMissing(id, false);
        return source;
      }
      final file = await _copyIn(_location(document));
      final lasting = document.access == DocumentAccessKind.persistent;
      await _update(
        id,
        DocumentsCompanion(
          privateFile: Value(file),
          access: const Value(DocumentAccessKind.privateCopy),
          sourceUri: lasting ? const Value.absent() : const Value(null),
          missing: const Value(false),
        ),
      );
      return FileSource(p.join(copies.path, file));
    } on DocumentFailure catch (failure) {
      if (failure.problem
          case DocumentProblem.notFound || DocumentProblem.accessLost) {
        await _setMissing(id, true);
      }
      rethrow;
    }
  }

  /// Puts the document on top of the recent list.
  Future<void> markOpened(
    int id, {
    required int pageCount,
    required bool locked,
    required int sizeBytes,
  }) => _update(
    id,
    DocumentsCompanion(
      lastOpenedAt: Value(_clock()),
      inHistory: const Value(true),
      missing: const Value(false),
      pageCount: Value(pageCount),
      locked: Value(locked),
      sizeBytes: Value(sizeBytes),
    ),
  );

  Future<void> savePage(int id, int page) => _saveReading(
    ReadingStatesCompanion.insert(
      documentId: Value(id),
      page: page,
      updatedAt: _clock(),
    ),
  );

  /// Keeps what changed since [before]. The rest still follows the settings.
  Future<void> saveView(
    int id,
    ReadingView view, {
    required ReadingView before,
    required int page,
  }) => _saveReading(
    ReadingStatesCompanion.insert(
      documentId: Value(id),
      page: page,
      scrolling: view.scrolling == before.scrolling
          ? const Value.absent()
          : Value(view.scrolling),
      fit: view.fit == before.fit ? const Value.absent() : Value(view.fit),
      turns: Value(view.turns),
      updatedAt: _clock(),
    ),
  );

  Future<void> _saveReading(ReadingStatesCompanion values) async {
    // The document may be gone by the time a late save arrives.
    if (await _byId(values.documentId.value).getSingleOrNull() == null) return;
    await _db.into(_db.readingStates).insertOnConflictUpdate(values);
  }

  /// Copies a borrowed file into the app, so that it still opens after the
  /// other app takes its permission back. Does nothing for other files.
  Future<void> keepCopy(int id) async {
    final document = await record(id);
    if (document.access != DocumentAccessKind.temporary) return;
    final file = await _copyIn(_location(document));
    await _update(
      id,
      DocumentsCompanion(
        privateFile: Value(file),
        access: const Value(DocumentAccessKind.privateCopy),
        // Another app may use the same address for a different file later.
        sourceUri: const Value(null),
        bookmark: const Value(null),
      ),
    );
    await _trimCopies(keep: id);
  }

  // Thumbnails

  Future<bool> needsThumbnail(int id) async {
    final document = await record(id);
    if (document.locked) return false;
    final file = document.thumbnailFile;
    return file == null || !File(p.join(thumbnails.path, file)).existsSync();
  }

  Future<void> saveThumbnail(int id, Uint8List png) async {
    final old = (await record(id)).thumbnailFile;
    final file = _newName('png');
    await thumbnails.create(recursive: true);
    await File(p.join(thumbnails.path, file)).writeAsBytes(png);
    await _update(id, DocumentsCompanion(thumbnailFile: Value(file)));
    await _deleteFile(thumbnails, old);
    final surplus =
        await (_db.select(_db.documents)
              ..where((row) => row.thumbnailFile.isNotNull())
              ..orderBy([(row) => OrderingTerm.desc(row.lastOpenedAt)])
              ..limit(-1, offset: thumbnailLimit))
            .get();
    for (final document in surplus) {
      await _update(
        document.id,
        const DocumentsCompanion(thumbnailFile: Value(null)),
      );
      await _deleteFile(thumbnails, document.thumbnailFile);
    }
  }

  /// Bytes used by the pictures of first pages.
  Future<int> thumbnailSize() async {
    if (!thumbnails.existsSync()) return 0;
    var total = 0;
    await for (final file in thumbnails.list()) {
      if (file is File) total += (await file.stat()).size;
    }
    return total;
  }

  /// Each picture is drawn again when its document is opened.
  Future<void> clearThumbnails() async {
    final drawn = await (_db.select(
      _db.documents,
    )..where((row) => row.thumbnailFile.isNotNull())).get();
    await _db
        .update(_db.documents)
        .write(const DocumentsCompanion(thumbnailFile: Value(null)));
    for (final document in drawn) {
      await _deleteFile(thumbnails, document.thumbnailFile);
    }
  }

  // Managing

  Future<bool> canRename(int id) async {
    final document = await record(id);
    if (document.sourceUri == null) return true;
    try {
      return (await _access.describe(_location(document))).canRename;
    } on DocumentFailure {
      return false;
    }
  }

  /// Renames the original, or only the entry when the app holds the copy.
  Future<void> rename(int id, String name) async {
    final document = await record(id);
    if (document.sourceUri == null) {
      return _update(id, DocumentsCompanion(displayName: Value(name)));
    }
    final details = await _access.rename(_location(document), name);
    await _update(
      id,
      DocumentsCompanion(
        sourceUri: Value(details.location.uri),
        bookmark: Value(details.location.bookmark),
        displayName: Value(details.name),
        modifiedAt: Value(details.modified ?? document.modifiedAt),
      ),
    );
  }

  Future<void> share(int id) async {
    final document = await record(id);
    final file = document.privateFile;
    if (file == null) {
      return _access.share(_location(document), document.displayName);
    }
    return _access.shareFile(p.join(copies.path, file), document.displayName);
  }

  /// Shows the system's print screen and waits until it is done with the file.
  ///
  /// Print services cannot ask for a password. For a locked document,
  /// [writeUnlocked] writes a copy without one, which is deleted afterwards.
  Future<void> print(
    int id, {
    required int pageCount,
    Future<void> Function(String path)? writeUnlocked,
  }) async {
    final document = await record(id);
    final name = document.displayName;
    if (writeUnlocked != null) {
      final file = _newName('pdf');
      await printing.create(recursive: true);
      try {
        final path = p.join(printing.path, file);
        await writeUnlocked(path);
        await _access.printFile(path, name, pageCount: pageCount);
      } finally {
        await _deleteFile(printing, file);
      }
    } else if (document.privateFile case final file?) {
      final path = p.join(copies.path, file);
      await _access.printFile(path, name, pageCount: pageCount);
    } else {
      await _access.print(_location(document), name, pageCount: pageCount);
    }
  }

  /// Points a missing document at the file the user found. Its page, bookmarks
  /// and favourite status stay. Returns the entry that has the file now.
  Future<int> relink(int id, String uri) async {
    final details = await _access.describe(DocumentLocation(uri));
    final other = await _byUri(details.location.uri);
    if (other != null && other.id != id) {
      // The file is already listed, so the missing entry is a duplicate.
      final missing = await record(id);
      await _handOver(missing, other);
      await _delete(missing);
      return other.id;
    }
    await _adopt(await record(id), details);
    await keepCopy(id);
    return id;
  }

  /// Adds or removes the star. Without a star, a document that is not in the
  /// recent list either is forgotten. The original stays.
  Future<void> setFavourite(int id, bool favourite) async {
    await _update(
      id,
      DocumentsCompanion(favouritedAt: Value(favourite ? _clock() : null)),
    );
    if (!favourite) await discardIfUnlisted(id);
  }

  /// Takes the document out of the recent list. The original stays.
  Future<void> removeFromHistory(int id) async {
    await _update(id, const DocumentsCompanion(inHistory: Value(false)));
    await discardIfUnlisted(id);
  }

  /// What [clearHistory] would delete for good.
  Future<({int copies, int bookmarks})> historyLosses() async {
    final leaving = await _onlyInHistory();
    final count = _db.bookmarks.id.count();
    final bookmarks = _db.selectOnly(_db.bookmarks)
      ..addColumns([count])
      ..where(_db.bookmarks.documentId.isIn(leaving.map((row) => row.id)));
    return (
      copies: leaving
          .where((row) => row.access == DocumentAccessKind.privateCopy)
          .length,
      bookmarks: (await bookmarks.getSingle()).read(count) ?? 0,
    );
  }

  /// Empties the recent list. Favourites, files made by the tools and all
  /// originals stay.
  Future<void> clearHistory() async {
    final leaving = await _onlyInHistory();
    await (_db.update(_db.documents)..where((row) => row.inHistory)).write(
      const DocumentsCompanion(inHistory: Value(false)),
    );
    for (final document in leaving) {
      await _delete(document);
    }
  }

  Future<List<DocumentRecord>> _onlyInHistory() =>
      (_db.select(_db.documents)..where(
            (row) =>
                row.inHistory &
                row.favouritedAt.isNull() &
                _isGenerated(row).not(),
          ))
          .get();

  /// Deletes an entry that is neither recent nor a favourite, for example
  /// after a file turned out not to be a PDF. Files made by a tool stay.
  Future<void> discardIfUnlisted(int id) async {
    final document = await _byId(id).getSingleOrNull();
    if (document == null ||
        document.inHistory ||
        document.favouritedAt != null ||
        document.access == DocumentAccessKind.generated) {
      return;
    }
    await _delete(document);
  }

  // Files made by the tools

  /// The newest file first.
  Stream<List<OutputSummary>> watchOutputs() {
    final query = _db.select(_db.outputs).join([
      innerJoin(
        _db.documents,
        _db.documents.id.equalsExp(_db.outputs.documentId),
      ),
      leftOuterJoin(
        _db.readingStates,
        _db.readingStates.documentId.equalsExp(_db.documents.id),
      ),
    ])..orderBy([OrderingTerm.desc(_db.outputs.documentId)]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          (
            document: _summary(
              row.readTable(_db.documents),
              row.readTableOrNull(_db.readingStates),
            ),
            tool: row.readTable(_db.outputs).tool,
            created: row.readTable(_db.outputs).createdAt.toLocal(),
          ),
      ],
    );
  }

  /// Moves finished files into the app and lists them. All or none of them.
  Future<List<int>> addOutputs(PdfTool tool, List<NewOutput> files) async {
    await copies.create(recursive: true);
    final moved = <String>[];
    try {
      return await _db.transaction(() async {
        final names = {
          for (final row in await (_db.select(
            _db.documents,
          )..where(_isGenerated)).get())
            row.displayName,
        };
        final ids = <int>[];
        for (final file in files) {
          final stored = _newName('pdf');
          final size = await File(file.path).length();
          await File(file.path).rename(p.join(copies.path, stored));
          moved.add(stored);
          final name = _unusedName(file.name, names);
          names.add(name);
          final id = await _db
              .into(_db.documents)
              .insert(
                DocumentsCompanion.insert(
                  privateFile: Value(stored),
                  access: DocumentAccessKind.generated,
                  displayName: name,
                  sizeBytes: Value(size),
                  modifiedAt: Value(_clock()),
                  pageCount: Value(file.pageCount),
                  addedAt: _clock(),
                ),
              );
          await _db
              .into(_db.outputs)
              .insert(
                OutputsCompanion.insert(
                  documentId: Value(id),
                  tool: tool,
                  createdAt: _clock(),
                ),
              );
          ids.add(id);
        }
        return ids;
      });
    } catch (_) {
      for (final file in moved) {
        await _deleteFile(copies, file);
      }
      rethrow;
    }
  }

  /// `Name (2).pdf` when `Name.pdf` is taken.
  static String _unusedName(String name, Set<String> taken) {
    if (!taken.contains(name)) return name;
    final base = p.basenameWithoutExtension(name);
    final ending = p.extension(name);
    var number = 2;
    while (taken.contains('$base ($number)$ending')) {
      number++;
    }
    return '$base ($number)$ending';
  }

  /// Deletes a file made by a tool, with everything kept about it.
  Future<void> deleteOutput(int id) async {
    final document = await record(id);
    if (document.access == DocumentAccessKind.generated) {
      await _delete(document);
    }
  }

  /// Lets the user store a copy outside the app. False when they did not.
  Future<bool> saveToPhone(int id) async {
    final document = await record(id);
    return _access.saveFile(
      p.join(copies.path, document.privateFile!),
      document.displayName,
    );
  }

  /// Checks which files are still there.
  Future<void> refreshAvailability() async {
    final documents = await (_db.select(
      _db.documents,
    )..where((row) => _listed(row) & row.privateFile.isNull())).get();
    if (documents.isEmpty) return;
    final found = await _access.exists(documents.map(_location).toList());
    final changed = [
      for (final (index, document) in documents.indexed)
        if (found[index] case final exists? when exists == document.missing)
          document,
    ];
    if (changed.isEmpty) return;
    // Together, so that the lists on screen are read and drawn again only once.
    await _db.batch((batch) {
      for (final document in changed) {
        batch.update(
          _db.documents,
          DocumentsCompanion(missing: Value(!document.missing)),
          where: (row) => row.id.equals(document.id),
        );
      }
    });
  }

  /// Removes what an interrupted earlier run left behind.
  Future<void> cleanUp() async {
    final leftovers =
        await (_db.select(_db.documents)..where(
              (row) =>
                  _listed(row).not() &
                  _isGenerated(row).not() &
                  row.addedAt.isSmallerThanValue(
                    _started.toUtc().millisecondsSinceEpoch,
                  ),
            ))
            .get();
    for (final document in leftovers) {
      await _delete(document);
    }
    final documents = await _db.select(_db.documents).get();
    await _deleteStrays(copies, {for (final d in documents) d.privateFile});
    await _deleteStrays(thumbnails, {
      for (final d in documents) d.thumbnailFile,
    });
    await _deleteStrays(printing, const {});
  }

  // Internal

  static Expression<bool> _listed($DocumentsTable row) =>
      row.inHistory | row.favouritedAt.isNotNull();

  static Expression<bool> _isGenerated($DocumentsTable row) =>
      row.access.equalsValue(DocumentAccessKind.generated);

  static DocumentLocation _location(DocumentRecord document) =>
      DocumentLocation(document.sourceUri!, document.bookmark);

  static DocumentAccessKind _kind(DocumentDetails details) => details.persistent
      ? DocumentAccessKind.persistent
      : DocumentAccessKind.temporary;

  SimpleSelectStatement<$DocumentsTable, DocumentRecord> _byId(int id) =>
      _db.select(_db.documents)..where((row) => row.id.equals(id));

  Future<DocumentRecord?> _byUri(String uri) => (_db.select(
    _db.documents,
  )..where((row) => row.sourceUri.equals(uri))).getSingleOrNull();

  Future<void> _update(int id, DocumentsCompanion values) => (_db.update(
    _db.documents,
  )..where((row) => row.id.equals(id))).write(values);

  Future<void> _setMissing(int id, bool missing) =>
      _update(id, DocumentsCompanion(missing: Value(missing)));

  DocumentSummary _summary(DocumentRecord document, ReadingState? reading) =>
      DocumentSummary(
        id: document.id,
        name: document.displayName,
        lastOpened: (document.lastOpenedAt ?? document.addedAt).toLocal(),
        sizeBytes: document.sizeBytes,
        modified: document.modifiedAt?.toLocal(),
        pageCount: document.pageCount,
        currentPage: reading?.page,
        thumbnailPath: switch (document.thumbnailFile) {
          final file? => p.join(thumbnails.path, file),
          null => null,
        },
        isFavourite: document.favouritedAt != null,
        isAvailable: !document.missing,
        isLocked: document.locked,
        isPrivateCopy: document.access == DocumentAccessKind.privateCopy,
        isGenerated: document.access == DocumentAccessKind.generated,
        inHistory: document.inHistory,
      );

  /// Returns null when the file has to be copied first.
  Future<DocumentSource?> _openRecord(DocumentRecord document) async {
    final file = document.privateFile;
    if (file == null) return _access.open(_location(document));
    final path = p.join(copies.path, file);
    if (!File(path).existsSync()) {
      throw const DocumentFailure(DocumentProblem.notFound);
    }
    return FileSource(path);
  }

  /// A known file was handed to the app again and may have changed.
  Future<void> _refresh(DocumentRecord known, DocumentDetails details) async {
    // A value the provider leaves out says nothing.
    final changed =
        details.sizeBytes != null && details.sizeBytes != known.sizeBytes ||
        details.modified != null &&
            details.modified!.millisecondsSinceEpoch !=
                known.modifiedAt?.millisecondsSinceEpoch;
    if (changed) {
      await _adopt(known, details);
    } else {
      await _update(
        known.id,
        DocumentsCompanion(
          displayName: Value(details.name),
          bookmark: Value(details.location.bookmark),
          missing: const Value(false),
        ),
      );
    }
  }

  /// Uses the file in [details] from now on, and forgets what was derived
  /// from the old one.
  Future<void> _adopt(DocumentRecord document, DocumentDetails details) async {
    final old = document.sourceUri;
    await _update(
      document.id,
      DocumentsCompanion(
        sourceUri: Value(details.location.uri),
        bookmark: Value(details.location.bookmark),
        privateFile: const Value(null),
        access: Value(_kind(details)),
        displayName: Value(details.name),
        sizeBytes: Value(details.sizeBytes),
        modifiedAt: Value(details.modified),
        fingerprint: const Value(null),
        thumbnailFile: const Value(null),
        missing: const Value(false),
      ),
    );
    await _deleteFile(copies, document.privateFile);
    await _deleteFile(thumbnails, document.thumbnailFile);
    if (old != null && old != details.location.uri) {
      await _releaseQuietly(_location(document));
    }
  }

  /// Gives [to] what the user kept about [from], unless it has its own.
  Future<void> _handOver(DocumentRecord from, DocumentRecord to) =>
      _db.transaction(() async {
        await _update(
          to.id,
          DocumentsCompanion(
            favouritedAt: Value(to.favouritedAt ?? from.favouritedAt),
            lastOpenedAt: Value(to.lastOpenedAt ?? from.lastOpenedAt),
            inHistory: Value(to.inHistory || from.inHistory),
          ),
        );
        final reading = await (_db.select(
          _db.readingStates,
        )..where((row) => row.documentId.equals(from.id))).getSingleOrNull();
        if (reading != null) {
          await _db
              .into(_db.readingStates)
              .insert(
                reading.copyWith(documentId: to.id),
                mode: InsertMode.insertOrIgnore,
              );
        }
        final bookmarks = await (_db.select(
          _db.bookmarks,
        )..where((row) => row.documentId.equals(from.id))).get();
        for (final bookmark in bookmarks) {
          await _db
              .into(_db.bookmarks)
              .insert(
                bookmark
                    .toCompanion(false)
                    .copyWith(
                      id: const Value.absent(),
                      documentId: Value(to.id),
                    ),
                mode: InsertMode.insertOrIgnore,
              );
        }
      });

  /// Compares contents only with files of the same size, so that opening a new
  /// file normally costs nothing extra. Two lasting originals with different
  /// names are two documents, even when their contents match.
  Future<({DocumentRecord? record, String? fingerprint, String? copy})>
  _findSameContent(DocumentDetails details) async {
    const none = (record: null, fingerprint: null, copy: null);
    final size = details.sizeBytes;
    if (size == null) return none;
    final candidates =
        await (_db.select(_db.documents)..where(
              (row) =>
                  _listed(row) &
                  _isGenerated(row).not() &
                  row.sizeBytes.equals(size),
            ))
            .get();
    candidates.removeWhere(
      (candidate) =>
          details.persistent &&
          candidate.access == DocumentAccessKind.persistent &&
          candidate.displayName != details.name,
    );
    if (candidates.isEmpty) return none;

    String? copy;
    var source = await _access.open(details.location);
    if (source == null) {
      copy = await _copyIn(details.location);
      source = FileSource(p.join(copies.path, copy));
    }
    final fingerprint = await _fingerprint(source);
    for (final candidate in candidates) {
      if (await _fingerprintOf(candidate) == fingerprint) {
        return (record: candidate, fingerprint: fingerprint, copy: copy);
      }
    }
    return (record: null, fingerprint: fingerprint, copy: copy);
  }

  Future<String?> _fingerprintOf(DocumentRecord document) async {
    if (document.fingerprint case final known?) return known;
    try {
      final source = await _openRecord(document);
      if (source == null) return null;
      final fingerprint = await _fingerprint(source);
      await _update(
        document.id,
        DocumentsCompanion(fingerprint: Value(fingerprint)),
      );
      return fingerprint;
    } on DocumentFailure {
      return null;
    }
  }

  static Future<String> _fingerprint(DocumentSource source) async {
    try {
      return await source.fingerprint();
    } finally {
      source.close();
    }
  }

  static final _random = Random();

  String _newName(String extension) =>
      '${_clock().microsecondsSinceEpoch.toRadixString(36)}'
      '${_random.nextInt(1 << 30).toRadixString(36)}.$extension';

  /// Copies the file into the app and returns the new file name.
  Future<String> _copyIn(DocumentLocation location) async {
    final name = _newName('pdf');
    await copies.create(recursive: true);
    try {
      await _access.copyTo(location, p.join(copies.path, name));
      return name;
    } catch (_) {
      await _deleteFile(copies, name);
      rethrow;
    }
  }

  Future<void> _trimCopies({required int keep}) async {
    final bookmarked = _db.selectOnly(_db.bookmarks, distinct: true)
      ..addColumns([_db.bookmarks.documentId]);
    final marked = {
      for (final row in await bookmarked.get())
        row.read(_db.bookmarks.documentId),
    };
    final documents =
        await (_db.select(_db.documents)
              ..where(
                (row) => row.privateFile.isNotNull() & _isGenerated(row).not(),
              )
              ..orderBy([(row) => OrderingTerm.desc(row.lastOpenedAt)]))
            .get();
    var total = 0;
    for (final document in documents) {
      total += document.sizeBytes ?? 0;
      if (total > copyBudget &&
          document.id != keep &&
          document.favouritedAt == null &&
          !marked.contains(document.id)) {
        await _delete(document);
      }
    }
  }

  /// Deletes the entry and the app's own files, never the original.
  Future<void> _delete(DocumentRecord document) async {
    await (_db.delete(
      _db.documents,
    )..where((row) => row.id.equals(document.id))).go();
    await _deleteFile(copies, document.privateFile);
    await _deleteFile(thumbnails, document.thumbnailFile);
    if (document.sourceUri != null) {
      await _releaseQuietly(_location(document));
    }
  }

  Future<void> _releaseQuietly(DocumentLocation location) async {
    try {
      await _access.release(location);
    } on DocumentFailure {
      // Nothing was held.
    }
  }

  static Future<void> _deleteFile(Directory folder, String? name) async {
    if (name == null) return;
    try {
      await File(p.join(folder.path, name)).delete();
    } on FileSystemException {
      // Already gone.
    }
  }

  Future<void> _deleteStrays(Directory folder, Set<String?> known) async {
    if (!folder.existsSync()) return;
    await for (final file in folder.list()) {
      if (file is File &&
          !known.contains(p.basename(file.path)) &&
          (await file.lastModified()).isBefore(_started)) {
        await _deleteFile(folder, p.basename(file.path));
      }
    }
  }
}

/// A finished file that is still in the working folder.
typedef NewOutput = ({String path, String name, int pageCount});

typedef OutputSummary = ({
  DocumentSummary document,
  PdfTool tool,
  DateTime created,
});

/// Overridden in `main` once the folders are known.
final documentRepositoryProvider = Provider<DocumentRepository>(
  (ref) => throw UnimplementedError('documentRepositoryProvider not set'),
);

final documentAccessProvider = Provider<DocumentAccess>(
  (ref) => throw UnimplementedError('documentAccessProvider not set'),
);

final documentsProvider = StreamProvider<List<DocumentSummary>>(
  (ref) => ref.watch(documentRepositoryProvider).watch(),
);

final outputsProvider = StreamProvider<List<OutputSummary>>(
  (ref) => ref.watch(documentRepositoryProvider).watchOutputs(),
);

/// Measured again whenever a list changes.
final thumbnailSizeProvider = FutureProvider.autoDispose<int>((ref) {
  ref
    ..watch(documentsProvider)
    ..watch(outputsProvider);
  return ref.watch(documentRepositoryProvider).thumbnailSize();
});
