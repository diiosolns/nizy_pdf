import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/documents/document_failure.dart';
import '../../data/documents/document_repository.dart';
import '../../data/documents/reading_view.dart';
import '../../data/pdf/pdf_engine.dart';
import '../../data/settings/settings_repository.dart';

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
    required this.id,
    required this.name,
    required this.document,
    required this.firstPage,
    required this.view,
  });

  final int id;
  final String name;
  final OpenPdf document;
  final int firstPage;
  final ReadingView view;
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
  int _page = 1;
  bool _pageUnsaved = false;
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
    _page = page;
    _pageUnsaved = true;
    _saveTimer ??= Timer(const Duration(seconds: 1), savePage);
  }

  void savePage() {
    _saveTimer?.cancel();
    _saveTimer = null;
    if (_pageUnsaved && _id != null) {
      unawaited(_documents.savePage(_id!, _page));
    }
    _pageUnsaved = false;
  }

  /// Changes how this document is shown, now and next time.
  Future<void> show(ReadingView view) async {
    final before = state;
    if (before is! ReaderReady || before.view == view) return;
    state = ReaderReady(
      id: before.id,
      name: before.name,
      document: before.document,
      firstPage: before.firstPage,
      view: view,
    );
    unawaited(
      _documents.saveView(before.id, view, before: before.view, page: _page),
    );
    if (view.turns != before.view.turns) await before.document.turn(view.turns);
  }

  /// Shows the system's print screen.
  Future<void> print() async {
    final open = _open!;
    await _documents.print(
      _id!,
      pageCount: open.pageCount,
      writeUnlocked: open.locked ? open.writeUnlocked : null,
    );
  }

  /// Work that waits until the first page is on screen.
  Future<void> firstPageShown() =>
      _settling ??= _settle(ref.read(pdfEngineProvider));

  Future<void> _start(PdfEngine engine) async {
    // Read now, because the user may leave during the waits below.
    final resume = ref.read(resumeProvider);
    final standard = ReadingView(
      scrolling: ref.read(scrollingProvider),
      fit: ref.read(fitProvider),
    );
    int? id;
    try {
      id = switch (target) {
        ListedTarget(:final id) => id,
        FileTarget(:final uri) => await _documents.resolve(uri),
      };
      final record = await _documents.record(id);
      final reading = await _documents.reading(id, standard: standard);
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
      _page = resume ? reading.page.clamp(1, count) : 1;
      await open.turn(reading.view.turns);
      if (!ref.mounted) return;
      state = ReaderReady(
        id: id,
        name: record.displayName,
        document: open,
        firstPage: _page,
        view: reading.view,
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
