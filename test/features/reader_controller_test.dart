import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizy_pdf/data/documents/document_failure.dart';
import 'package:nizy_pdf/data/documents/document_repository.dart';
import 'package:nizy_pdf/data/documents/reading_view.dart';
import 'package:nizy_pdf/data/settings/settings_repository.dart';
import 'package:nizy_pdf/features/reader/reader_controller.dart';

import '../support/library.dart';
import '../support/test_app.dart';

const _uri = 'content://files/a.pdf';
const _target = FileTarget(_uri);

/// These tests use the real PDF engine on real files.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestLibrary library;
  late ProviderContainer container;

  Future<void> startApp() async {
    container = ProviderContainer.test(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(await loadSettings()),
        documentRepositoryProvider.overrideWithValue(library.documents),
      ],
    );
  }

  setUp(() async {
    resetPreferences();
    library = TestLibrary();
    await startApp();
  });

  ReaderController controller() =>
      container.read(readerProvider(_target).notifier);

  /// Waits for the next state of kind [T].
  Future<T> until<T extends ReaderState>() async {
    final subscription = container.listen(readerProvider(_target), (_, _) {});
    addTearDown(subscription.close);
    for (var i = 0; i < 500; i++) {
      if (subscription.read() case final T state) return state;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    fail('Still ${subscription.read()}');
  }

  Future<void> leave() async {
    container.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }

  test('opens through a descriptor and draws the thumbnail', () async {
    library.addFile(_uri);
    final ready = await until<ReaderReady>();
    expect(ready.name, 'a.pdf');
    expect(ready.document.pageCount, 3);
    expect(ready.firstPage, 1);

    await controller().firstPageShown();
    final document = await library.only();
    expect(document.pageCount, 3);
    final bytes = File(document.thumbnailPath!).readAsBytesSync();
    final image = (await (await ui.instantiateImageCodec(
      bytes,
    )).getNextFrame()).image;
    expect((image.width, image.height), (216, 284));
  });

  test('a file over 1 MB is read piece by piece', () async {
    final file = library.addFile(_uri).file;
    // PDF readers look for the end mark near the end, so repeat the ending.
    final text = file.readAsBytesSync();
    final padding = List.filled(2 * 1024 * 1024, 0x20);
    final marker = String.fromCharCodes(text).lastIndexOf('startxref');
    file.writeAsBytesSync([
      ...text.sublist(0, marker),
      ...padding,
      ...text.sublist(marker),
    ]);
    final ready = await until<ReaderReady>();
    expect(ready.document.pageCount, 3);
  });

  test('comes back to the last page', () async {
    library.addFile(_uri);
    await until<ReaderReady>();
    controller().pageChanged(2);
    await leave();
    await startApp();
    expect((await until<ReaderReady>()).firstPage, 2);
  });

  test('starts on the first page when resuming is off', () async {
    library.addFile(_uri);
    await until<ReaderReady>();
    controller().pageChanged(2);
    await leave();
    resetPreferences({'resume': false});
    await startApp();
    expect((await until<ReaderReady>()).firstPage, 1);
    // The place is not forgotten, in case resuming is switched on again.
    await leave();
    resetPreferences();
    await startApp();
    expect((await until<ReaderReady>()).firstPage, 2);
  });

  test('follows the settings except where the document differs', () async {
    library.addFile(_uri);
    final before = (await until<ReaderReady>()).view;
    expect(before, const ReadingView());
    await controller().show(before.copyWith(fit: PageFit.page));
    await leave();
    resetPreferences({'scrolling': 'horizontal', 'fit': 'width'});
    await startApp();
    final view = (await until<ReaderReady>()).view;
    expect(view.scrolling, PageScrolling.horizontal);
    expect(view.fit, PageFit.page);
  });

  test('leaving at once still keeps a borrowed file', () async {
    library.addFile(_uri, persistent: false);
    await until<ReaderReady>();
    await leave();
    expect((await library.only()).isPrivateCopy, isTrue);
  });

  group('a locked file', () {
    setUp(() {
      lockedPdf.copySync(library.addFile(_uri).file.path);
    });

    test('asks again after a wrong password, then opens', () async {
      expect((await until<ReaderNeedsPassword>()).wasWrong, isFalse);
      controller().submitPassword('wrong');
      expect((await until<ReaderNeedsPassword>()).wasWrong, isTrue);
      controller().submitPassword('siri');
      expect((await until<ReaderReady>()).document.pageCount, 2);

      await controller().firstPageShown();
      final document = await library.only();
      expect(document.isLocked, isTrue);
      expect(document.thumbnailPath, isNull);
    });

    test('is not listed when the user gives up', () async {
      await until<ReaderNeedsPassword>();
      await leave();
      final rows = library.database.select(library.database.documents);
      expect(await rows.get(), isEmpty);
    });
  });

  for (final (name, content) in [
    ('damaged', '%PDF-1.7 and then nothing useful'),
    ('empty', ''),
    ('not a PDF', 'Dear customer'),
  ]) {
    test('a file that is $name is refused and not listed', () async {
      library.addFile(_uri, content: content);
      final failed = await until<ReaderFailed>();
      expect(failed.problem, DocumentProblem.corrupt);
      expect(await library.list(), isEmpty);
    });
  }

  test('withdrawn permission is explained', () async {
    library.addFile(_uri).revoked = true;
    final failed = await until<ReaderFailed>();
    expect(failed.problem, DocumentProblem.accessLost);
  });
}
