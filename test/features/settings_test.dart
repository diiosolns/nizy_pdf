import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizy_pdf/app/app_links.dart';
import 'package:nizy_pdf/core/widgets/document_tiles.dart';
import 'package:nizy_pdf/data/documents/bookmark_repository.dart';
import 'package:nizy_pdf/features/reader/reader_view.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../support/fake_device.dart';
import '../support/fake_launcher.dart';
import '../support/library.dart';
import '../support/test_app.dart';

void main() {
  const uri = 'content://files/Report.pdf';
  late TestLibrary library;
  late FakeDevice device;

  setUp(() {
    resetPreferences();
    device = FakeDevice();
  });

  Future<void> restart(WidgetTester tester, {AppLinks? links}) async {
    await tester.runAsync(
      () async => tester.pumpWidget(
        await buildApp(library: library, device: device, links: links),
      ),
    );
    await settle(tester);
  }

  /// Starts on the Settings tab.
  Future<void> start(
    WidgetTester tester, {
    Future<void> Function(TestLibrary library)? prepare,
    AppLinks? links,
    Size size = const Size(390, 1300),
    double textScale = 1,
  }) async {
    setScreen(tester, size, textScale: textScale);
    await tester.runAsync(() async {
      library = TestLibrary();
      await prepare?.call(library);
    });
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await restart(tester, links: links);
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await reveal(tester, finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> openReport(WidgetTester tester) async {
    await tap(tester, find.text('Home'));
    await tester.tap(find.byType(DocumentRow));
    await settle(tester, rounds: 40);
  }

  Finder row(String title) => find.ancestor(
    of: find.text(title),
    matching: find.byType(MergeSemantics),
  );

  group('language', () {
    testWidgets('changes at once and stays after a restart', (tester) async {
      await start(tester);
      await tap(tester, find.text('Language'));
      await tap(tester, find.text('Kiswahili'));
      expect(find.text('Mipangilio'), findsNWidgets(2));
      expect(find.text('Lugha'), findsOneWidget);

      await restart(tester);
      expect(find.text('Fungua PDF'), findsOneWidget);
      // Words of Flutter itself follow too.
      final context = tester.element(find.text('Fungua PDF'));
      expect(MaterialLocalizations.of(context).copyButtonLabel, 'Nakili');
    });

    for (final (phone, expected) in [
      (const Locale('sw', 'TZ'), 'Mwanzo'),
      (const Locale('en', 'GB'), 'Home'),
      (const Locale('fr', 'FR'), 'Home'),
    ]) {
      testWidgets('follows a phone in $phone', (tester) async {
        tester.platformDispatcher.localesTestValue = [phone];
        await start(tester);
        expect(find.text(expected), findsOneWidget);
      });
    }

    testWidgets('screen readers hear pages in Kiswahili', (tester) async {
      resetPreferences({'language': 'sw'});
      final semantics = tester.ensureSemantics();
      await start(
        tester,
        prepare: (library) async {
          handbook.copySync(library.addFile(uri).file.path);
          await library.openLikeReader(uri);
        },
      );
      await tap(tester, find.text('Mwanzo'));
      await tester.tap(find.byType(DocumentRow));
      await settle(tester, rounds: 60);
      expect(find.bySemanticsLabel(RegExp('^Ukurasa 1')), findsWidgets);
      expect(find.bySemanticsLabel(RegExp('^Page ')), findsNothing);
      semantics.dispose();
    });
  });

  group('reading', () {
    Future<void> one(TestLibrary library) async {
      library.addFile(uri);
      final id = await library.openLikeReader(uri);
      await library.documents.savePage(id, 2);
    }

    testWidgets('scrolling and zoom apply to files without their own', (
      tester,
    ) async {
      await start(tester, prepare: one);
      await tap(tester, find.text('Scrolling'));
      expect(find.textContaining('except those you set'), findsOneWidget);
      await tap(tester, find.text('Horizontal, one page at a time'));
      await tap(tester, find.text('Zoom'));
      await tap(tester, find.text('Fit page'));
      await openReport(tester);
      final view = tester.widget<ReaderView>(find.byType(ReaderView));
      expect(view.ready.view.scrolling.name, 'horizontal');
      expect(view.ready.view.fit.name, 'page');
    });

    testWidgets('without resuming, files open on page 1', (tester) async {
      await start(tester, prepare: one);
      await tap(tester, find.text('Home'));
      expect(find.text('Continue reading'), findsOneWidget);
      await tap(tester, find.byIcon(Icons.tune_rounded));
      await tap(tester, find.text('Resume where I stopped'));
      await openReport(tester);
      expect(find.text('Page 1 of 3'), findsOneWidget);
      await tap(tester, find.byType(BackButton));
      expect(find.text('Continue reading'), findsNothing);
    });

    testWidgets('the screen stays on only in the reader', (tester) async {
      await start(tester, prepare: one);
      await openReport(tester);
      expect(find.byType(PdfViewer), findsOneWidget);
      expect(device.screenKeptOn, isFalse);
      await tap(tester, find.byType(BackButton));

      await tap(tester, find.byIcon(Icons.tune_rounded));
      await tap(tester, find.text('Keep screen on while reading'));
      expect(device.screenKeptOn, isFalse);
      await openReport(tester);
      expect(device.screenKeptOn, isTrue);
      await tap(tester, find.byType(BackButton));
      expect(device.screenKeptOn, isFalse);
    });

    testWidgets('the screen stays on from one file to the next', (
      tester,
    ) async {
      resetPreferences({'keep_screen_on': true});
      await start(
        tester,
        prepare: (library) async {
          await one(library);
          library.addFile('content://files/Next.pdf');
        },
      );
      await openReport(tester);
      library.access.send('content://files/Next.pdf');
      await settle(tester, rounds: 40);
      expect(find.text('Next.pdf'), findsOneWidget);
      expect(device.screenKeptOn, isTrue);
    });
  });

  group('storage', () {
    testWidgets('thumbnails can be cleared and come back', (tester) async {
      await start(
        tester,
        prepare: (library) async {
          library.addFile(uri);
          final id = await library.openLikeReader(uri);
          await library.documents.saveThumbnail(id, Uint8List(2000));
        },
      );
      expect(
        find.descendant(
          of: row('Clear thumbnails'),
          matching: find.text('2 KB'),
        ),
        findsOneWidget,
      );
      await tap(tester, find.text('Clear thumbnails'));
      await tap(tester, find.text('Clear'));
      expect(find.text('Thumbnails cleared'), findsOneWidget);
      expect(find.text('0 B'), findsOneWidget);
      expect(library.namesIn(library.thumbnails), isEmpty);

      await openReport(tester);
      await tap(tester, find.byType(BackButton));
      expect(library.namesIn(library.thumbnails), hasLength(1));
    });

    testWidgets('history says what goes, and can be kept', (tester) async {
      await start(
        tester,
        prepare: (library) async {
          library
            ..addFile(uri)
            ..addFile(
              'content://chat/Lent.pdf',
              content: 'x',
              persistent: false,
            )
            ..addFile('content://files/Star.pdf', content: 'yy');
          final id = await library.openLikeReader(uri);
          await library.openLikeReader('content://chat/Lent.pdf');
          final star = await library.openLikeReader('content://files/Star.pdf');
          await library.documents.setFavourite(star, true);
          final bookmarks = BookmarkRepository(library.database);
          await bookmarks.toggle(id, 1);
          await bookmarks.toggle(id, 2);
          await bookmarks.toggle(star, 1);
        },
      );
      await tap(tester, find.text('Clear history'));
      expect(find.textContaining('1 file came from another'), findsOneWidget);
      expect(
        find.textContaining('2 bookmarks will be deleted'),
        findsOneWidget,
      );
      await tap(tester, find.text('Cancel'));
      expect(find.text('3 files'), findsOneWidget);

      await tap(tester, find.text('Clear history'));
      await tap(tester, find.text('Clear'));
      expect(find.text('History cleared'), findsOneWidget);
      expect(find.text('0 files'), findsNWidgets(2));
      await tap(tester, find.text('Home'));
      expect(find.text('Open your first PDF'), findsOneWidget);
      await tap(tester, find.text('Favourites'));
      expect(find.text('Star.pdf'), findsOneWidget);
    });
  });

  group('about', () {
    testWidgets('shows no action that is not set up', (tester) async {
      await start(tester);
      for (final title in [
        'Rate Nizy PDF',
        'Share Nizy PDF',
        'Contact developer',
        'Ad choices',
      ]) {
        expect(find.text(title), findsNothing);
      }
      await tap(tester, find.text('Privacy policy'));
      expect(find.text('Questions'), findsNothing);
    });

    testWidgets('rates, shares and writes to the developer', (tester) async {
      final launcher = FakeLauncher();
      UrlLauncherPlatform.instance = launcher;
      const store = 'https://play.google.com/store/apps/details?id=x';
      await start(
        tester,
        links: const AppLinks(contactEmail: 'hi@example.com', playStore: store),
      );
      await tap(tester, find.text('Rate Nizy PDF'));
      await tap(tester, find.text('Contact developer'));
      expect(launcher.opened, [
        '$store externalApplication',
        'mailto:hi@example.com?subject=Nizy%20PDF%200.1.0 externalApplication',
      ]);
      await tap(tester, find.text('Share Nizy PDF'));
      expect(device.shared.single, endsWith(store));
      await tap(tester, find.text('Privacy policy'));
      await reveal(tester, find.text('Write to hi@example.com.'));
    });
  });

  // A layout overflow fails these tests by itself.
  for (final language in ['en', 'sw']) {
    for (final (size, scale, theme) in const [
      (Size(320, 568), 2.0, 'light'),
      (Size(844, 390), 2.0, 'dark'),
      (Size(1180, 820), 1.0, 'light'),
    ]) {
      testWidgets('fits and is accessible, $language, $size', (tester) async {
        resetPreferences({'language': language, 'theme': theme});
        final semantics = tester.ensureSemantics();
        await start(
          tester,
          size: size,
          textScale: scale,
          prepare: (library) async {
            library.addFile(uri);
            await library.openLikeReader(uri);
          },
          links: const AppLinks(
            contactEmail: 'hi@example.com',
            playStore: 'https://example.com',
          ),
        );
        Future<void> check() async {
          await settle(tester);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }

        Finder title(String en, String sw) =>
            find.text(language == 'en' ? en : sw);
        await check();
        await tap(tester, title('Scrolling', 'Kusogeza kurasa'));
        await check();
        await tester.binding.handlePopRoute();
        await settle(tester);
        await tap(tester, title('Clear history', 'Futa historia'));
        await check();
        await tap(tester, title('Cancel', 'Ghairi'));
        await tap(tester, title('Privacy policy', 'Sera ya faragha'));
        await check();
        await tester.drag(
          find.byType(CustomScrollView).last,
          const Offset(0, -5000),
        );
        await check();
        semantics.dispose();
      });
    }
  }
}
