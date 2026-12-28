import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizy_pdf/core/widgets/document_tiles.dart';
import 'package:nizy_pdf/data/documents/bookmark_repository.dart';
import 'package:pdfrx/pdfrx.dart';

import '../support/library.dart';
import '../support/test_app.dart';

/// The whole app on a real database and PDF engine. Only other apps, the
/// picker and the share sheet are faked.
void main() {
  setUp(resetPreferences);

  const uri = 'content://files/Report.pdf';

  List<String> rowNames(WidgetTester tester) => [
    for (final row in tester.widgetList<DocumentRow>(find.byType(DocumentRow)))
      row.document.name,
  ];

  /// Starts the app after [prepare] has filled the library.
  Future<TestLibrary> start(
    WidgetTester tester, {
    Future<void> Function(TestLibrary library)? prepare,
    String? incoming,
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    setScreen(tester, size, textScale: textScale);
    late TestLibrary library;
    await tester.runAsync(() async {
      library = TestLibrary();
      await prepare?.call(library);
      await tester.pumpWidget(
        await buildApp(library: library, incoming: incoming),
      );
    });
    await settle(tester);
    // Stops the app before the test ends, so that no timer is left.
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
    });
    return library;
  }

  Future<void> openMenu(WidgetTester tester, String name) async {
    await tester.tap(find.byTooltip('More options for $name').first);
    await settle(tester);
  }

  testWidgets('pick, read, go back and find it in Recent', (tester) async {
    final library = await start(
      tester,
      prepare: (library) async => library.addFile(uri),
    );
    expect(find.text('Open your first PDF'), findsOneWidget);
    library.access.nextPick = uri;
    await tester.tap(find.text('Open PDF'));
    await settle(tester, rounds: 40);
    expect(find.byType(PdfViewer), findsOneWidget);
    expect(find.text('Page 1 of 3'), findsOneWidget);
    expect(find.byType(NavigationBar).hitTestable(), findsNothing);

    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(rowNames(tester), ['Report.pdf']);
    expect(find.textContaining('3 pages'), findsOneWidget);
    final row = tester.widget<DocumentRow>(find.byType(DocumentRow));
    expect(row.document.thumbnailPath, isNotNull);
  });

  testWidgets('closing the picker changes nothing', (tester) async {
    await start(tester);
    await tester.tap(find.text('Open PDF'));
    await settle(tester);
    expect(find.text('Open your first PDF'), findsOneWidget);
  });

  testWidgets('a file from another app starts in the reader, Back goes Home', (
    tester,
  ) async {
    await start(
      tester,
      incoming: uri,
      prepare: (library) async => library.addFile(uri, persistent: false),
    );
    await settle(tester, rounds: 30);
    expect(find.byType(PdfViewer), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(rowNames(tester), ['Report.pdf']);
  });

  testWidgets('a file from another app opens while the app runs', (
    tester,
  ) async {
    final library = await start(
      tester,
      prepare: (library) async {
        library.addFile(uri);
        // Other bytes, or it would count as the same document.
        library
            .addFile('content://chat/Invoice.pdf', persistent: false)
            .file
            .writeAsStringSync('\n% invoice', mode: FileMode.append);
      },
    );
    for (final (sent, name) in [
      (uri, 'Report.pdf'),
      ('content://chat/Invoice.pdf', 'Invoice.pdf'),
    ]) {
      library.access.send(sent);
      await settle(tester, rounds: 40);
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text(name)),
        findsOneWidget,
      );
    }
  });

  testWidgets('a locked file asks for its password', (tester) async {
    await start(
      tester,
      incoming: uri,
      prepare: (library) async =>
          lockedPdf.copySync(library.addFile(uri).file.path),
    );
    await settle(tester, rounds: 30);
    expect(find.text('This PDF is locked'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'wrong');
    await tester.tap(find.text('Open'));
    await settle(tester, rounds: 20);
    expect(find.text('That password is not right. Try again.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'siri');
    await tester.tap(find.text('Open'));
    await settle(tester, rounds: 30);
    expect(find.byType(PdfViewer), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.bySemanticsLabel(RegExp('Locked')), findsOneWidget);
  });

  testWidgets('a damaged file says so and leads back', (tester) async {
    await start(
      tester,
      incoming: uri,
      prepare: (library) async => library.addFile(uri, content: 'not a pdf'),
    );
    await settle(tester, rounds: 20);
    expect(find.text('The file is damaged or is not a PDF.'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await settle(tester);
    expect(find.text('Open your first PDF'), findsOneWidget);
  });

  Future<void> three(TestLibrary library) async {
    for (final (name, content) in [
      ('Beta.pdf', 'middle'),
      ('alpha.pdf', 'longest one'),
      ('Gamma report.pdf', 'tiny'),
    ]) {
      library.addFile('content://files/$name', content: content);
      await library.openLikeReader('content://files/$name');
    }
  }

  testWidgets('sorting and the grid are remembered after a restart', (
    tester,
  ) async {
    final library = await start(tester, prepare: three);
    expect(rowNames(tester), ['Gamma report.pdf', 'alpha.pdf', 'Beta.pdf']);
    await tester.tap(find.byTooltip('Sort'));
    await settle(tester);
    await tester.tap(find.text('Name'));
    await settle(tester);
    expect(rowNames(tester), ['alpha.pdf', 'Beta.pdf', 'Gamma report.pdf']);
    await tester.tap(find.text('Z to A'));
    await settle(tester);
    expect(rowNames(tester), ['Gamma report.pdf', 'Beta.pdf', 'alpha.pdf']);
    await tester.tapAt(const Offset(200, 40));
    await settle(tester);
    await tester.tap(find.byTooltip('Show as grid'));
    await settle(tester);

    await tester.pumpWidget(await buildApp(library: library));
    await settle(tester);
    final tiles = tester.widgetList<DocumentGridTile>(
      find.byType(DocumentGridTile),
    );
    expect(tiles.map((tile) => tile.document.name), [
      'Gamma report.pdf',
      'Beta.pdf',
      'alpha.pdf',
    ]);
  });

  testWidgets('search finds by name and explains an empty result', (
    tester,
  ) async {
    await start(tester, prepare: three);
    await tester.tap(find.byTooltip('Search'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'REPORT');
    await settle(tester);
    expect(rowNames(tester), ['Gamma report.pdf']);
    await tester.enterText(find.byType(TextField), 'nothing like it');
    await settle(tester);
    expect(find.text('Nothing found'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await settle(tester);
    expect(rowNames(tester), hasLength(3));
  });

  testWidgets('Continue reading shows the last unfinished document', (
    tester,
  ) async {
    await start(
      tester,
      prepare: (library) async {
        library
          ..addFile(uri)
          ..addFile('content://files/Done.pdf', content: 'done');
        await library.documents.savePage(await library.openLikeReader(uri), 2);
        await library.documents.savePage(
          await library.openLikeReader('content://files/Done.pdf'),
          3,
        );
      },
    );
    final card = find.byType(ContinueReadingCard);
    expect(
      find.descendant(of: card, matching: find.text('Report.pdf')),
      findsOneWidget,
    );
    await tester.tap(card);
    await settle(tester, rounds: 40);
    expect(find.text('Page 2 of 3'), findsOneWidget);
  });

  testWidgets('rename, share and file information', (tester) async {
    final library = await start(
      tester,
      prepare: (library) async {
        library.addFile(uri, canRename: true);
        await library.openLikeReader(uri);
      },
    );
    await openMenu(tester, 'Report.pdf');
    await tester.tap(find.text('Rename'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'a/b');
    await tester.tap(find.widgetWithText(TextButton, 'Rename'));
    await settle(tester);
    expect(find.textContaining('A name cannot contain'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Report 2027');
    await tester.tap(find.widgetWithText(TextButton, 'Rename'));
    await settle(tester);
    expect(rowNames(tester), ['Report 2027.pdf']);

    await openMenu(tester, 'Report 2027.pdf');
    await tester.tap(find.text('Share'));
    await settle(tester);
    expect(library.access.shared, [
      'content://files/Report 2027.pdf as Report 2027.pdf',
    ]);

    await openMenu(tester, 'Report 2027.pdf');
    await tester.tap(find.text('File information'));
    await settle(tester);
    expect(find.text('In its original place'), findsOneWidget);
  });

  testWidgets('removing a copy asks first, an original does not', (
    tester,
  ) async {
    final library = await start(
      tester,
      prepare: (library) async {
        library
          ..addFile(uri)
          ..addFile(
            'content://chat/Invoice.pdf',
            content: 'invoice',
            persistent: false,
          );
        await library.openLikeReader(uri);
        await library.openLikeReader('content://chat/Invoice.pdf');
      },
    );
    await openMenu(tester, 'Report.pdf');
    await tester.tap(find.text('Remove from history'));
    await settle(tester);
    expect(rowNames(tester), ['Invoice.pdf']);
    expect(find.textContaining('was not deleted'), findsOneWidget);

    await openMenu(tester, 'Invoice.pdf');
    await tester.tap(find.text('Remove from history'));
    await settle(tester);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(rowNames(tester), ['Invoice.pdf']);
    await openMenu(tester, 'Invoice.pdf');
    await tester.tap(find.text('Remove from history'));
    await settle(tester);
    await tester.tap(find.text('Remove'));
    await settle(tester);
    expect(find.text('Open your first PDF'), findsOneWidget);
    expect(library.namesIn(library.copies), isEmpty);
  });

  group('favourites', () {
    Future<void> openTab(WidgetTester tester) async {
      await tester.tap(find.text('Favourites'));
      await settle(tester);
    }

    Future<void> choose(WidgetTester tester, String name, String item) async {
      await openMenu(tester, name);
      await tester.tap(find.text(item));
      await settle(tester);
    }

    Future<int> withTwo(TestLibrary library) async {
      await three(library);
      final documents = await library.list();
      for (final document in documents) {
        if (document.name != 'Beta.pdf') {
          await library.documents.setFavourite(document.id, true);
        }
      }
      return documents.first.id;
    }

    testWidgets('a star puts a document on the tab, also after a restart', (
      tester,
    ) async {
      final library = await start(tester, prepare: three);
      await openTab(tester);
      expect(find.text('No favourites yet'), findsOneWidget);
      expect(find.byTooltip('Sort').hitTestable(), findsNothing);
      await tester.tap(find.text('Home'));
      await settle(tester);
      await choose(tester, 'alpha.pdf', 'Add to favourites');
      expect(find.text('Added to favourites'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Favourite')), findsWidgets);

      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(library.restart);
      await tester.pumpWidget(await buildApp(library: library));
      await settle(tester);
      await openTab(tester);
      expect(rowNames(tester), ['alpha.pdf']);
      await choose(tester, 'alpha.pdf', 'Remove from favourites');
      expect(find.text('No favourites yet'), findsOneWidget);
      expect(find.textContaining('was not deleted'), findsOneWidget);
      await tester.tap(find.text('Home'));
      await settle(tester);
      expect(rowNames(tester), hasLength(3));
    });

    testWidgets('can be sorted, and stay when history is cleared', (
      tester,
    ) async {
      await start(tester, prepare: withTwo);
      await openTab(tester);
      expect(rowNames(tester), ['Gamma report.pdf', 'alpha.pdf']);
      await tester.tap(find.byTooltip('Sort'));
      await settle(tester);
      await tester.tap(find.text('Name'));
      await settle(tester);
      await tester.tapAt(const Offset(200, 40));
      await settle(tester);
      expect(rowNames(tester), ['alpha.pdf', 'Gamma report.pdf']);
      await choose(tester, 'alpha.pdf', 'Remove from history');
      expect(rowNames(tester), ['alpha.pdf', 'Gamma report.pdf']);
      await tester.tap(find.text('Home'));
      await settle(tester);
      expect(rowNames(tester), ['Beta.pdf', 'Gamma report.pdf']);
    });

    testWidgets('the last star and bookmarks are not lost without asking', (
      tester,
    ) async {
      final library = await start(
        tester,
        prepare: (library) async {
          library.addFile(uri);
          final id = await library.openLikeReader(uri);
          await library.documents.setFavourite(id, true);
          await library.documents.removeFromHistory(id);
          final bookmarks = BookmarkRepository(library.database);
          await bookmarks.toggle(id, 1);
          await bookmarks.toggle(id, 2);
        },
      );
      await openTab(tester);
      await choose(tester, 'Report.pdf', 'Remove from favourites');
      expect(find.textContaining('Its 2 bookmarks'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await settle(tester);
      expect(rowNames(tester), ['Report.pdf']);
      await choose(tester, 'Report.pdf', 'Remove from favourites');
      await tester.tap(find.text('Remove'));
      await settle(tester);
      expect(await tester.runAsync(library.list), isEmpty);
    });

    for (final (size, scale) in const [
      (Size(320, 568), 2.0),
      (Size(844, 390), 2.0),
      (Size(1180, 820), 1.0),
    ]) {
      testWidgets('fit and are accessible, $size', (tester) async {
        final semantics = tester.ensureSemantics();
        await start(tester, size: size, textScale: scale, prepare: withTwo);
        await openTab(tester);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });
    }
  });

  testWidgets('a missing file found in the list opens that entry', (
    tester,
  ) async {
    const other = 'content://files/Other.pdf';
    final library = await start(
      tester,
      prepare: (library) async {
        library
          ..addFile(uri, content: 'gone')
          ..addFile(other);
        await library.openLikeReader(other);
        await library.openLikeReader(uri);
      },
    );
    library.access.files.remove(uri);
    library.access.nextPick = other;
    await tester.tap(find.text('Report.pdf'));
    await settle(tester, rounds: 20);
    await tester.tap(find.text('Find file'));
    await settle(tester, rounds: 40);
    expect(find.byType(PdfViewer), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(rowNames(tester), ['Other.pdf']);
  });

  testWidgets('a missing file can be found again', (tester) async {
    final library = await start(
      tester,
      prepare: (library) async {
        library.addFile(uri);
        await library.openLikeReader(uri);
        library.access.files.clear();
        library.addFile('content://files/Moved.pdf');
      },
    );
    expect(find.text('File moved or deleted'), findsOneWidget);
    library.access.nextPick = 'content://files/Moved.pdf';
    await tester.tap(find.text('Find file'));
    await settle(tester);
    expect(rowNames(tester), ['Moved.pdf']);
    expect(find.text('File moved or deleted'), findsNothing);
  });

  // A layout overflow fails these tests by itself.
  for (final size in const [Size(320, 568), Size(844, 390)]) {
    testWidgets('new screens fit at 200% text, $size', (tester) async {
      final semantics = tester.ensureSemantics();
      Future<void> check() async {
        await settle(tester);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }

      final library = await start(
        tester,
        size: size,
        textScale: 2,
        prepare: (library) async {
          library.addFile(uri, persistent: false);
          await library.openLikeReader(uri);
          lockedPdf.copySync(
            library.addFile('content://files/Locked.pdf').file.path,
          );
          library.addFile('content://files/Bad.pdf', content: 'bad');
        },
      );
      await tester.tap(find.byTooltip('Search'));
      await check();
      await openMenu(tester, 'Report.pdf');
      await check();
      await tester.ensureVisible(find.text('Rename'));
      await tester.tap(find.text('Rename'));
      await check();
      await tester.tap(find.text('Cancel'));
      await settle(tester);
      await openMenu(tester, 'Report.pdf');
      await tester.ensureVisible(find.text('Remove from history'));
      await tester.tap(find.text('Remove from history'));
      await check();
      library.access.send('content://files/Locked.pdf');
      await settle(tester, rounds: 20);
      expect(find.text('This PDF is locked'), findsOneWidget);
      await check();
      library.access.send('content://files/Bad.pdf');
      await settle(tester, rounds: 20);
      expect(find.text('This file cannot be opened'), findsOneWidget);
      await check();
      semantics.dispose();
    });
  }
}
