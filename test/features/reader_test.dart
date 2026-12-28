import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizy_pdf/features/reader/find_bar.dart';
import 'package:nizy_pdf/features/reader/reader_bars.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../support/library.dart';
import '../support/test_app.dart';

class _Launcher extends UrlLauncherPlatform with MockPlatformInterfaceMixin {
  final opened = <String>[];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    opened.add('$url ${options.mode.name}');
    return true;
  }
}

/// The reader in the whole app, with the real PDF engine.
void main() {
  const uri = 'content://files/Handbook.pdf';
  late TestLibrary library;

  setUp(resetPreferences);

  Future<void> start(WidgetTester tester) async {
    await tester.runAsync(
      () async =>
          tester.pumpWidget(await buildApp(library: library, incoming: uri)),
    );
    await settle(tester, rounds: 40);
  }

  Future<void> read(
    WidgetTester tester,
    File file, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    setScreen(tester, size, textScale: textScale);
    await tester.runAsync(() async {
      library = TestLibrary();
      file.copySync(library.addFile(uri).file.path);
    });
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await start(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
  }

  PdfViewerController viewer(WidgetTester tester) =>
      tester.widget<PdfViewer>(find.byType(PdfViewer)).controller!;

  /// Where a point of a page is on the screen. PDF counts from the bottom.
  Offset onScreen(WidgetTester tester, int page, double x, double y) {
    final controller = viewer(tester);
    final area = controller.calcRectForRectInsidePage(
      pageNumber: page,
      rect: PdfRect(x, y, x + 1, y - 1),
    );
    return tester.getTopLeft(find.byType(PdfViewer)) +
        controller.documentToLocal(area.topLeft);
  }

  bool controlsShown(WidgetTester tester) =>
      find.text('Low light').hitTestable().evaluate().isNotEmpty;

  Future<void> tapPage(WidgetTester tester) async {
    await tester.tapAt(const Offset(200, 420));
    // A second tap could still make it a double tap.
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);
  }

  group('moving', () {
    testWidgets('a page starts below the bar and fills the width', (
      tester,
    ) async {
      await read(tester, handbook);
      final top = onScreen(tester, 1, 0, 842);
      expect(top.dy, greaterThanOrEqualTo(ReaderTopBar.height));
      expect(top.dy, lessThan(ReaderTopBar.height + 20));
      expect(top.dx, closeTo(8, 4));
      expect(onScreen(tester, 1, 595, 842).dx, closeTo(382, 4));
    });

    testWidgets('go to a page by number, thumbnail and slider', (tester) async {
      await read(tester, handbook);
      await tap(tester, find.text('Pages'));
      expect(find.byType(PdfPageView), findsWidgets);
      await tester.enterText(find.byType(TextField), '9');
      await tap(tester, find.text('Go'));
      expect(find.text('Enter a number from 1 to 6.'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '4');
      await tap(tester, find.text('Go'));
      expect(find.text('Page 4 of 6'), findsOneWidget);
      expect(onScreen(tester, 4, 0, 842).dy, closeTo(ReaderTopBar.height, 20));

      await tap(tester, find.text('Pages'));
      await tap(tester, find.bySemanticsLabel('Page 2'));
      expect(find.text('Page 2 of 6'), findsOneWidget);

      final slider = tester.getRect(find.byType(Slider));
      await tester.timedDragFrom(
        slider.center,
        Offset(slider.width, 0),
        const Duration(milliseconds: 300),
      );
      await settle(tester);
      expect(find.text('Page 6 of 6'), findsOneWidget);
    });

    testWidgets('the outline leads to a place on a page', (tester) async {
      await read(tester, handbook);
      await tap(tester, find.text('Pages'));
      await tap(tester, find.text('Outline'));
      expect(find.text('Chapter 6'), findsOneWidget);
      await tap(tester, find.text('Lower section'));
      final y = onScreen(tester, 2, 72, 290).dy;
      expect(y, inInclusiveRange(ReaderTopBar.height, 400));
    });

    testWidgets('a PDF without an outline says so', (tester) async {
      await read(tester, scan);
      await tap(tester, find.text('Pages'));
      await tap(tester, find.text('Outline'));
      expect(find.text('This PDF has no outline.'), findsOneWidget);
    });

    testWidgets('double tap zooms in and back', (tester) async {
      await read(tester, handbook);
      final home = viewer(tester).currentZoom;
      Future<void> doubleTap() async {
        await tester.tapAt(const Offset(200, 420));
        await tester.pump(const Duration(milliseconds: 80));
        await tester.tapAt(const Offset(200, 420));
        await settle(tester);
      }

      await doubleTap();
      expect(viewer(tester).currentZoom, closeTo(home * 2.5, 0.01));
      await doubleTap();
      expect(viewer(tester).currentZoom, closeTo(home, 0.01));
    });
  });

  group('controls', () {
    testWidgets('hide while reading and come back with a tap', (tester) async {
      await read(tester, handbook);
      expect(controlsShown(tester), isTrue);
      await tester.drag(find.byType(PdfViewer), const Offset(0, -200));
      await settle(tester);
      expect(controlsShown(tester), isFalse);
      expect(find.byType(BackButton).hitTestable(), findsNothing);
      await tapPage(tester);
      expect(controlsShown(tester), isTrue);
      await tapPage(tester);
      expect(controlsShown(tester), isFalse);
    });

    testWidgets('stay for a screen reader', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(accessibleNavigation: true);
      await read(tester, handbook);
      await tester.drag(find.byType(PdfViewer), const Offset(0, -200));
      await settle(tester);
      expect(controlsShown(tester), isTrue);
    });
  });

  testWidgets('the view and page come back after a restart', (tester) async {
    await read(tester, handbook);
    final size = viewer(tester).layout.pageLayouts.first;
    expect(size.height, greaterThan(size.width));

    await tap(tester, find.text('View'));
    await tap(tester, find.text('Horizontal, one page at a time'));
    await tap(tester, find.text('Fit page'));
    await tap(tester, find.text('Right'));
    await tester.tapAt(const Offset(200, 40));
    await settle(tester);
    await tap(tester, find.text('Pages'));
    await tester.enterText(find.byType(TextField), '3');
    await tap(tester, find.text('Go'));
    expect(find.text('Page 3 of 6'), findsOneWidget);
    await tap(tester, find.text('Low light'));

    await tester.pumpWidget(const SizedBox());
    await settle(tester);
    await tester.runAsync(library.restart);
    await start(tester);
    expect(find.text('Page 3 of 6'), findsOneWidget);
    final pages = viewer(tester).layout.pageLayouts;
    expect(pages[0].width, greaterThan(pages[0].height));
    expect(pages[1].left, greaterThan(pages[0].right));
    final params = tester.widget<PdfViewer>(find.byType(PdfViewer)).params;
    expect(params.darkMode, isNotNull);
  });

  testWidgets('horizontal pages can fill the width', (tester) async {
    await read(tester, handbook, size: const Size(844, 390));
    await tap(tester, find.text('View'));
    await tap(tester, find.text('Horizontal, one page at a time'));
    final width =
        onScreen(tester, 1, 595, 842).dx - onScreen(tester, 1, 0, 842).dx;
    expect(width, greaterThan(780));
    await tester.scrollUntilVisible(
      find.text('Fit page'),
      50,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, find.text('Fit page'));
    final small =
        onScreen(tester, 1, 595, 842).dx - onScreen(tester, 1, 0, 842).dx;
    expect(small, lessThan(300));
  });

  group('bookmarks', () {
    bool marked(WidgetTester tester) =>
        find.byIcon(Icons.bookmark_rounded).evaluate().isNotEmpty;

    Future<void> goTo(WidgetTester tester, int page) async {
      await tap(tester, find.text('Pages'));
      await tester.enterText(find.byType(TextField), '$page');
      await tap(tester, find.text('Go'));
    }

    Future<void> openList(WidgetTester tester) async {
      await tap(tester, find.text('Pages'));
      await tap(tester, find.text('Bookmarks'));
    }

    Future<void> name(WidgetTester tester, String name) async {
      await tap(tester, find.byTooltip('More options for Page 4'));
      await tap(tester, find.text('Add name'));
      await tester.enterText(find.byType(TextField).last, name);
      await tap(tester, find.text('Save'));
    }

    testWidgets('mark a page, name it and lead back after a restart', (
      tester,
    ) async {
      await read(tester, handbook);
      await openList(tester);
      expect(find.textContaining('No bookmarks yet'), findsOneWidget);
      await tester.tapAt(const Offset(200, 20));
      await settle(tester);

      await goTo(tester, 4);
      await tap(tester, find.text('Bookmark'));
      expect(marked(tester), isTrue);
      await goTo(tester, 1);
      expect(marked(tester), isFalse);
      await openList(tester);
      await name(tester, 'Rent');
      expect(find.text('Rent'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await settle(tester);
      await tester.runAsync(library.restart);
      await start(tester);
      expect(find.text('Page 1 of 6'), findsOneWidget);
      await openList(tester);
      await tap(tester, find.text('Rent'));
      expect(find.text('Page 4 of 6'), findsOneWidget);
      expect(marked(tester), isTrue);
    });

    testWidgets('a named one comes back with Undo', (tester) async {
      await read(tester, handbook);
      await goTo(tester, 4);
      await tap(tester, find.text('Bookmark'));
      // Without a name there is nothing to lose.
      await tap(tester, find.text('Bookmark'));
      expect(marked(tester), isFalse);
      expect(find.byType(SnackBar), findsNothing);

      await tap(tester, find.text('Bookmark'));
      await openList(tester);
      await name(tester, 'Rent');
      await tester.tapAt(const Offset(200, 20));
      await settle(tester);
      await tap(tester, find.text('Bookmark'));
      expect(marked(tester), isFalse);
      // The message leaves the buttons free.
      expect(controlsShown(tester), isTrue);
      await tap(tester, find.text('Undo'));
      expect(marked(tester), isTrue);
      await openList(tester);
      expect(find.text('Rent'), findsOneWidget);
      await tap(tester, find.byTooltip('More options for Rent'));
      await tap(tester, find.text('Remove'));
      expect(find.textContaining('No bookmarks yet'), findsOneWidget);
    });

    testWidgets('a page that a shorter file lost is explained', (tester) async {
      await read(tester, handbook);
      await goTo(tester, 6);
      await tap(tester, find.text('Bookmark'));
      await tester.pumpWidget(const SizedBox());
      await settle(tester);
      await tester.runAsync(() async {
        await library.restart();
        threePages.copySync(library.access.files[uri]!.file.path);
      });
      await start(tester);
      expect(find.text('Page 3 of 3'), findsOneWidget);
      await openList(tester);
      expect(find.text('No longer in this file'), findsOneWidget);
      await tap(tester, find.text('Page 6'));
      expect(find.text('No longer in this file'), findsOneWidget);
    });
  });

  testWidgets('the star is in the menu', (tester) async {
    await read(tester, handbook);
    await tap(tester, find.byTooltip('More options'));
    await tap(tester, find.text('Add to favourites'));
    expect(find.text('Added to favourites'), findsOneWidget);
    final listed = await tester.runAsync(library.only);
    expect(listed!.isFavourite, isTrue);
    await tap(tester, find.byTooltip('More options'));
    await tap(tester, find.text('Remove from favourites'));
    final after = await tester.runAsync(library.only);
    expect(after!.isFavourite, isFalse);
  });

  testWidgets('wide pages count as read at the end', (tester) async {
    await read(tester, handbook);
    await tap(tester, find.text('View'));
    await tap(tester, find.text('Right'));
    await tester.tapAt(const Offset(200, 20));
    await settle(tester);
    // Several pages are on screen together.
    for (var i = 0; i < 6; i++) {
      await tester.drag(find.byType(PdfViewer), const Offset(0, -500));
      await settle(tester);
    }
    expect(viewer(tester).pageNumber, 6);
  });

  testWidgets('two pages on one screen do not take turns', (tester) async {
    await read(tester, scan);
    await tap(tester, find.text('View'));
    await tap(tester, find.text('Right'));
    await tester.tapAt(const Offset(200, 20));
    await settle(tester);
    final seen = <int?>{};
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      seen.add(viewer(tester).pageNumber);
    }
    expect(seen, hasLength(1));
  });

  group('search', () {
    test('matches words in any case and across lines', () {
      final pattern = findPattern(' long  rains. ')!;
      expect(pattern.hasMatch('the Long\r\nrains. Every'), isTrue);
      expect(pattern.hasMatch('long rainsX'), isFalse);
      expect(findPattern('  '), isNull);
      expect(findPattern('(a')!.hasMatch('(A)'), isTrue);
    });

    testWidgets('steps through the matches and round again', (tester) async {
      await read(tester, handbook);
      await tap(tester, find.text('Search'));
      await tester.enterText(find.byType(TextField), 'HARVEST');
      await settle(tester, rounds: 40);
      expect(find.text('1 of 12'), findsOneWidget);
      await tap(tester, find.byTooltip('Next match'));
      expect(find.text('2 of 12'), findsOneWidget);
      await tap(tester, find.byTooltip('Previous match'));
      await tap(tester, find.byTooltip('Previous match'));
      expect(find.text('12 of 12'), findsOneWidget);
      expect(viewer(tester).pageNumber, 6);
      // The match is not under the bar.
      final match = onScreen(tester, 6, 72, 684);
      expect(match.dy, inInclusiveRange(ReaderTopBar.height, 844));
      await tap(tester, find.byTooltip('Next match'));
      expect(find.text('1 of 12'), findsOneWidget);

      // Back closes the search, not the document.
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(FindBar), findsNothing);
      expect(find.byType(PdfViewer), findsOneWidget);
    });

    testWidgets('starts at the page being read', (tester) async {
      await read(tester, handbook);
      await tap(tester, find.text('Pages'));
      await tester.enterText(find.byType(TextField), '4');
      await tap(tester, find.text('Go'));
      await tap(tester, find.text('Search'));
      await tester.enterText(find.byType(TextField), 'harvest');
      await settle(tester, rounds: 40);
      expect(viewer(tester).pageNumber, 4);
      expect(find.text('7 of 12'), findsOneWidget);
    });

    testWidgets('says when a word is not there', (tester) async {
      await read(tester, handbook);
      await tap(tester, find.text('Search'));
      await tester.enterText(find.byType(TextField), 'zebra');
      await settle(tester, rounds: 40);
      expect(find.text('No matches'), findsOneWidget);
    });

    testWidgets('explains a scan', (tester) async {
      await read(tester, scan);
      await tap(tester, find.text('Search'));
      await tester.enterText(find.byType(TextField), 'harvest');
      await settle(tester, rounds: 40);
      expect(find.textContaining('no text to search'), findsOneWidget);
    });
  });

  testWidgets('low light darkens pictures only in a scan', (tester) async {
    PdfDarkModeSettings? mode() =>
        tester.widget<PdfViewer>(find.byType(PdfViewer)).params.darkMode;
    await read(tester, handbook);
    await tap(tester, find.text('Low light'));
    expect(mode()!.excludeImages, isTrue);
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
    await read(tester, scan);
    expect(mode()!.excludeImages, isFalse);
  });

  group('links', () {
    late _Launcher launcher;
    setUp(() => UrlLauncherPlatform.instance = launcher = _Launcher());

    Future<void> tapLink(WidgetTester tester, double y) async {
      await tester.tapAt(onScreen(tester, 1, 100, y));
      await tester.pump(const Duration(milliseconds: 400));
      await settle(tester);
    }

    testWidgets('inside the document go straight there', (tester) async {
      await read(tester, handbook);
      await tapLink(tester, 605);
      expect(viewer(tester).pageNumber, 3);
    });

    testWidgets('to a website are shown first', (tester) async {
      await read(tester, handbook);
      await tapLink(tester, 545);
      expect(find.text('https://example.com/a?b=c'), findsOneWidget);
      await tap(tester, find.text('Cancel'));
      expect(launcher.opened, isEmpty);
      await tapLink(tester, 545);
      await tap(tester, find.text('Open'));
      expect(launcher.opened, [
        'https://example.com/a?b=c externalApplication',
      ]);
    });

    testWidgets('of another kind do nothing', (tester) async {
      await read(tester, handbook);
      await tapLink(tester, 485);
      expect(launcher.opened, isEmpty);
      expect(
        find.text('Nizy PDF does not open this kind of link.'),
        findsOneWidget,
      );
    });
  });

  group('text and printing', () {
    Future<void> longPressText(WidgetTester tester) async {
      await tester.longPressAt(onScreen(tester, 1, 120, 694));
      await settle(tester, rounds: 20);
    }

    Future<void> openPrint(WidgetTester tester) async {
      await tap(tester, find.byTooltip('More options'));
      await tap(tester, find.text('Print'));
    }

    testWidgets('a long press selects a word to copy', (tester) async {
      await read(tester, handbook);
      await longPressText(tester);
      final selection = viewer(tester).textSelectionDelegate;
      expect(selection.hasSelectedText, isTrue);
      expect(find.text('Copy'), findsOneWidget);
    });

    testWidgets('the author can forbid copying and printing', (tester) async {
      await read(tester, restricted);
      await longPressText(tester);
      expect(viewer(tester).textSelectionDelegate.hasSelectedText, isFalse);
      expect(find.textContaining('does not allow copying'), findsOneWidget);
      await openPrint(tester);
      expect(find.textContaining('does not allow printing'), findsOneWidget);
      expect(library.access.printed, isEmpty);
    });

    testWidgets('prints and shares the original', (tester) async {
      await read(tester, handbook);
      await openPrint(tester);
      final printed = library.access.printed.single;
      expect((printed.name, printed.pages), ('Handbook.pdf', 6));
      expect(printed.bytes, handbook.readAsBytesSync());
      await tap(tester, find.byTooltip('Share'));
      expect(library.access.shared, ['$uri as Handbook.pdf']);
    });

    testWidgets('says when the phone cannot print', (tester) async {
      await read(tester, handbook);
      library.access.canPrint = false;
      await openPrint(tester);
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  for (final size in const [Size(320, 568), Size(844, 390)]) {
    testWidgets('fits at 200% text, $size', (tester) async {
      await read(tester, handbook, size: size, textScale: 2);
      expect(tester.takeException(), isNull);
      await tap(tester, find.text('Bookmark'));
      await tap(tester, find.text('Pages'));
      await tap(tester, find.text('Bookmarks'));
      await tap(tester, find.byTooltip('More options for Page 1'));
      await tap(tester, find.text('Add name'));
      expect(tester.takeException(), isNull);
      await tap(tester, find.text('Cancel'));
      await tester.binding.handlePopRoute();
      await settle(tester);
      for (final button in ['Pages', 'View']) {
        await tap(tester, find.text(button));
        expect(tester.takeException(), isNull);
        await tester.binding.handlePopRoute();
        await settle(tester);
      }
      await tap(tester, find.text('Search'));
      await tester.enterText(find.byType(TextField), 'harvest');
      await settle(tester, rounds: 30);
      expect(tester.takeException(), isNull);
    });
  }

  for (final theme in ['light', 'dark']) {
    testWidgets('meets the accessibility guidelines, $theme', (tester) async {
      resetPreferences({'theme': theme});
      final semantics = tester.ensureSemantics();
      // The handbook has links. pdfrx reads their words as page text and
      // gives the links themselves no label.
      await read(tester, threePages);
      Future<void> check() async {
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }

      await check();
      await tap(tester, find.text('Low light'));
      await check();
      await tap(tester, find.text('Bookmark'));
      await check();
      await tap(tester, find.text('Pages'));
      await tap(tester, find.text('Bookmarks'));
      await check();
      await tap(tester, find.byTooltip('More options for Page 1'));
      await tap(tester, find.text('Add name'));
      await check();
      await tap(tester, find.text('Cancel'));
      await tester.tapAt(const Offset(200, 20));
      await settle(tester);
      await tap(tester, find.text('View'));
      await check();
      semantics.dispose();
    });
  }
}
