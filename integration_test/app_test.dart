import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizy_pdf/app/routes.dart';
import 'package:nizy_pdf/data/settings/settings_repository.dart';
import 'package:nizy_pdf/features/reader/reader_bars.dart';
import 'package:nizy_pdf/main.dart' as app;
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

/// The real app on a real phone or emulator, with nothing faked. The test adds
/// two documents to the app's lists.
///
///     flutter drive --profile --driver=test_driver/integration_test.dart \
///       --target=integration_test/app_test.dart
///
/// Only a run with `--profile` on a real phone gives meaningful times.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized()
    ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  /// Waits for real work, because a slow phone has no fixed speed.
  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    final end = DateTime.now().add(const Duration(minutes: 3));
    while (finder.evaluate().isEmpty) {
      if (DateTime.now().isAfter(end)) fail('Never appeared: $finder');
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await waitFor(tester, finder);
    await tester.tap(finder.first);
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('read, search, mark a page and find it again', (tester) async {
    final report = <String, Object?>{'mode': _mode};
    // Without this, typing does nothing outside debug mode.
    tester.testTextInput.register();
    final clock = Stopwatch()..start();
    await app.main();
    await waitFor(tester, find.byType(Scaffold));
    // The phone may use Kiswahili, and the test looks for English words.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    await container
        .read(languagePreferenceProvider.notifier)
        .set(LanguagePreference.en);
    await waitFor(tester, find.text('Open PDF').hitTestable());
    report['home_ms'] = clock.elapsedMilliseconds;

    // Written after the start, which clears out unknown files. The app's own
    // file provider then lends them through the same way as another app.
    Future<String> lend(String name, int pages) async {
      final support = await getApplicationSupportDirectory();
      final folder = Directory('${support.path}/library/copies')
        ..createSync(recursive: true);
      File('${folder.path}/$name').writeAsBytesSync(_textPdf(pages));
      return 'content://com.diiosolns.nizypdf.files/documents/$name';
    }

    final long = await lend('integration-long.pdf', 300);
    final short = await lend('integration-short.pdf', 3);
    GoRouter router() =>
        GoRouter.of(tester.element(find.byType(Scaffold).first));

    clock.reset();
    router().go(Routes.file(long));
    await waitFor(tester, find.text('Page 1 of 300'));
    report['open_300_pages_ms'] = clock.elapsedMilliseconds;
    final viewer = tester.widget<PdfViewer>(find.byType(PdfViewer)).controller!;

    // Scrolling, with the time each frame took.
    final frames = <FrameTiming>[];
    void collect(List<FrameTiming> timings) => frames.addAll(timings);
    SchedulerBinding.instance.addTimingsCallback(collect);
    for (var i = 0; i < 10; i++) {
      await tester.fling(find.byType(PdfViewer), const Offset(0, -400), 3000);
      await tester.pump(const Duration(milliseconds: 600));
    }
    // Timings arrive in groups, at most a second late.
    await tester.pump(const Duration(seconds: 2));
    SchedulerBinding.instance.removeTimingsCallback(collect);
    report['scroll'] = _summary(frames);
    report['memory_mb'] = ProcessInfo.currentRss ~/ (1024 * 1024);
    report['peak_memory_mb'] = ProcessInfo.maxRss ~/ (1024 * 1024);
    expect(viewer.pageNumber, greaterThan(1));
    expect(find.text('Low light').hitTestable(), findsNothing);

    // The controls come back, then a search leads to the only match.
    await tester.tap(find.byType(PdfViewer));
    await tap(tester, find.text('Search').hitTestable());
    clock.reset();
    await tester.enterText(find.byType(TextField), 'needle60');
    while (viewer.pageNumber != 60 && clock.elapsed.inMinutes < 3) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    report['search_60_pages_ms'] = clock.elapsedMilliseconds;
    expect(viewer.pageNumber, 60);
    await tap(tester, find.byTooltip('Close search'));
    await tap(tester, find.text('Bookmark').hitTestable());
    await waitFor(tester, find.text('Page 60 of 300'));
    await tap(tester, find.byType(BackButton));

    // Home lists it, and it opens where reading stopped.
    await waitFor(tester, find.text('Continue reading'));
    router().go(Routes.file(long));
    await waitFor(tester, find.text('Page 60 of 300'));
    await tap(tester, find.text('Pages').hitTestable());
    await tap(tester, find.text('Bookmarks'));
    expect(find.widgetWithText(ListTile, 'Page 60'), findsOneWidget);
    router().go(Routes.home);

    // Another document replaces it.
    router().go(Routes.file(short));
    await waitFor(tester, find.text('Page 1 of 3'));
    expect(find.byType(ReaderBottomBar), findsOneWidget);
    router().go(Routes.home);
    await waitFor(tester, find.text('Open PDF').hitTestable());

    binding.reportData = report;
    debugPrint('Measured: ${jsonEncode(report)}');
  });
}

const _mode = bool.fromEnvironment('dart.vm.product')
    ? 'release'
    : bool.fromEnvironment('dart.vm.profile')
    ? 'profile'
    : 'debug';

Map<String, Object> _summary(List<FrameTiming> frames) {
  List<double> sorted(Duration Function(FrameTiming) time) =>
      [for (final frame in frames) time(frame).inMicroseconds / 1000]..sort();
  double at(List<double> times, double part) =>
      times.isEmpty ? 0 : times[((times.length - 1) * part).round()];
  final build = sorted((frame) => frame.buildDuration);
  final raster = sorted((frame) => frame.rasterDuration);
  return {
    'frames': frames.length,
    'build_ms_median': at(build, 0.5),
    'build_ms_90': at(build, 0.9),
    'raster_ms_median': at(raster, 0.5),
    'raster_ms_90': at(raster, 0.9),
    'over_16_ms': frames
        .where((f) => f.buildDuration + f.rasterDuration > _frame)
        .length,
  };
}

const _frame = Duration(microseconds: 16667);

/// A plain PDF with 40 lines of text on every page. Each page has one word
/// that is nowhere else.
List<int> _textPdf(int pages) {
  final out = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[];
  void object(String body) {
    offsets.add(out.length);
    out.write('${offsets.length} 0 obj\n$body\nendobj\n');
  }

  object('<</Type/Catalog/Pages 2 0 R>>');
  final kids = [for (var n = 0; n < pages; n++) '${4 + 2 * n} 0 R'].join(' ');
  object('<</Type/Pages/Count $pages/Kids[$kids]>>');
  object('<</Type/Font/Subtype/Type1/BaseFont/Helvetica>>');
  for (var n = 1; n <= pages; n++) {
    object(
      '<</Type/Page/Parent 2 0 R/MediaBox[0 0 595 842]'
      '/Resources<</Font<</F1 3 0 R>>>>/Contents ${3 + 2 * n} 0 R>>',
    );
    final text = StringBuffer(
      'BT /F1 11 Tf 16 TL 60 780 Td (needle$n) Tj T*\n',
    );
    for (var line = 0; line < 40; line++) {
      text.write(
        '(Line $line of the report about roads, water and rain.) Tj T*\n',
      );
    }
    text.write('ET');
    object('<</Length ${text.length}>>stream\n$text\nendstream');
  }
  final table = out.length;
  out.write('xref\n0 ${offsets.length + 1}\n0000000000 65535 f \n');
  for (final offset in offsets) {
    out.write('${'$offset'.padLeft(10, '0')} 00000 n \n');
  }
  out.write(
    'trailer<</Size ${offsets.length + 1}/Root 1 0 R>>\n'
    'startxref\n$table\n%%EOF',
  );
  return ascii.encode(out.toString());
}
