import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/documents/document_failure.dart';
import '../../data/documents/document_repository.dart';
import '../../data/pdf/pdf_engine.dart';

/// What the reader was asked to open.
sealed class ReaderTarget {
  const ReaderTarget();
}

class ListedTarget extends ReaderTarget {
  const ListedTarget(this.id);

  final int id;

  @override
  bool operator ==(Object other) => other is ListedTarget && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class FileTarget extends ReaderTarget {
  const FileTarget(this.uri);

  final String uri;

  @override
  bool operator ==(Object other) => other is FileTarget && other.uri == uri;

  @override
  int get hashCode => uri.hashCode;
}

sealed class ReaderState {
  const ReaderState();
}

class ReaderLoading extends ReaderState {
  const ReaderLoading();
}

class ReaderNeedsPassword extends ReaderState {
  const ReaderNeedsPassword({required this.wasWrong});

  /// A password was tried and refused.
  final bool wasWrong;
}

class ReaderReady extends ReaderState {
  const ReaderReady({
    required this.name,
    required this.document,
    required this.firstPage,
  });

  final String name;
  final OpenPdf document;
  final int firstPage;
}

class ReaderFailed extends ReaderState {
  const ReaderFailed(this.problem);

  final DocumentProblem problem;
}

final readerProvider = NotifierProvider.autoDispose
    .family<ReaderController, ReaderState, ReaderTarget>(ReaderController.new);

/// Opens one document and remembers where the reader is.
///
/// The password lives only in the PDF engine while the document is open.
class ReaderController extends Notifier<ReaderState> {
  ReaderController(this.target);

  final ReaderTarget target;

  late DocumentRepository _documents;
  int? _id;
  OpenPdf? _open;
  Completer<String?>? _password;
  bool _asked = false;
  int? _unsavedPage;
  Timer? _saveTimer;
  Future<void>? _settling;

  @override
  ReaderState build() {
    _documents = ref.watch(documentRepositoryProvider);
    _id = null;
    _open = null;
    _asked = false;
    _settling = null;
    ref.onDispose(_close);
    unawaited(_start(ref.watch(pdfEngineProvider)));
    return const ReaderLoading();
  }

  void submitPassword(String password) {
    final waiting = _password;
    _password = null;
    state = const ReaderLoading();
    waiting?.complete(password);
  }

  /// Groups saves, because pages change quickly while scrolling.
  void pageChanged(int page) {
    _unsavedPage = page;
    _saveTimer ??= Timer(const Duration(seconds: 1), savePage);
  }

  void savePage() {
    _saveTimer?.cancel();
    _saveTimer = null;
    final page = _unsavedPage;
    _unsavedPage = null;
    if (page != null && _id != null) {
      unawaited(_documents.savePage(_id!, page));
    }
  }

  /// Work that waits until the first page is on screen.
  Future<void> firstPageShown() =>
      _settling ??= _settle(ref.read(pdfEngineProvider));

  Future<void> _start(PdfEngine engine) async {
    int? id;
    try {
      id = switch (target) {
        ListedTarget(:final id) => id,
        FileTarget(:final uri) => await _documents.resolve(uri),
      };
      final record = await _documents.record(id);
      final page = await _documents.page(id);
      final source = await _documents.open(id);
      final open = await engine.open(source, askPassword: _askPassword);
      if (!ref.mounted) {
        await open.close();
        await _documents.discardIfUnlisted(id);
        return;
      }
      _id = id;
      _open = open;
      final count = open.pageCount;
      state = ReaderReady(
        name: record.displayName,
        document: open,
        firstPage: (page ?? 1).clamp(1, count),
      );
      await _documents.markOpened(
        id,
        pageCount: count,
        locked: open.locked,
        sizeBytes: open.sizeBytes,
      );
    } on PasswordCancelled {
      await _documents.discardIfUnlisted(id!);
    } catch (error) {
      if (id != null) await _documents.discardIfUnlisted(id);
      if (!ref.mounted) return;
      state = ReaderFailed(
        error is DocumentFailure ? error.problem : DocumentProblem.unknown,
      );
    }
  }

  Future<String?> _askPassword() {
    if (!ref.mounted) return Future.value();
    state = ReaderNeedsPassword(wasWrong: _asked);
    _asked = true;
    return (_password = Completer()).future;
  }

  Future<void> _settle(PdfEngine engine) async {
    final id = _id!;
    await _keepCopy(id);
    try {
      if (!ref.mounted || !await _documents.needsThumbnail(id)) return;
      final png = await engine.thumbnail(_open!);
      if (png != null) await _documents.saveThumbnail(id, png);
    } catch (_) {
      // The list shows a drawn page instead.
    }
  }

  Future<void> _keepCopy(int id) async {
    try {
      await _documents.keepCopy(id);
    } on DocumentFailure {
      // The document stays readable now, and later offers Find file.
    }
  }

  void _close() {
    savePage();
    _password?.complete(null);
    _password = null;
    final open = _open;
    final id = _id;
    if (open == null || id == null) return;
    // Leaving before the first page appeared must not lose a borrowed file.
    if (_settling == null) unawaited(_keepCopy(id));
    unawaited(open.close());
  }
}
