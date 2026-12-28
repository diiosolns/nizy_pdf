import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:nizy_pdf/core/widgets/document_tiles.dart';
import 'package:nizy_pdf/data/pdf/pdf_engine.dart';
import 'package:nizy_pdf/features/tools/merge_setup.dart';
import 'package:pdfrx/pdfrx.dart';

import '../support/library.dart';
import '../support/test_app.dart';

/// The tools in the whole app, with real files, database and PDF engine. Only
/// the pickers, sharing and saving outside the app are faked.
void main() {
  setUp(resetPreferences);

  late TestLibrary library;

  /// Starts the app on the Tools tab.
  Future<void> start(
    WidgetTester tester, {
    Map<String, File> files = const {},
    Set<String> opened = const {},
    List<String> pictures = const [],
    Size size = const Size(390, 844),
    double textScale = 1,
    bool dark = false,
  }) async {
    setScreen(tester, size, textScale: textScale);
    if (dark) resetPreferences({'theme': 'dark'});
    await tester.runAsync(() async {
      library = TestLibrary();
      for (final MapEntry(key: name, value: file) in files.entries) {
        file.copySync(library.addFile('content://files/$name').file.path);
        if (opened.contains(name)) {
          await library.openLikeReader('content://files/$name');
        }
      }
      await tester.pumpWidget(
        await buildApp(library: library, pictures: pictures),
      );
    });
    await settle(tester);
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      // Open files close now, and the database has to be done with that.
      await settle(tester);
    });
    await tester.tap(find.text('Tools').last);
    await settle(tester);
  }

  /// Scrolls to [finder], which a long list may not have built yet.
  Future<void> reveal(WidgetTester tester, Finder finder) async {
    for (final step in [-150.0, 150.0]) {
      for (var i = 0; i < 25 && finder.evaluate().isEmpty; i++) {
        await tester.drag(
          find.byType(Scrollable).hitTestable().last,
          Offset(0, step),
        );
        await tester.pump(const Duration(milliseconds: 400));
      }
    }
    await tester.ensureVisible(finder);
  }

  Future<void> tap(
    WidgetTester tester,
    Finder finder, {
    int rounds = 14,
  }) async {
    await reveal(tester, finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester, rounds: rounds);
  }

  /// Opens a tool on the file that the picker returns.
  Future<void> openTool(WidgetTester tester, String tool, String name) async {
    library.access.nextPick = 'content://files/$name';
    await tap(tester, find.text(tool), rounds: 24);
  }

  /// Waits for the result screen.
  Future<void> finish(WidgetTester tester, String title) async {
    for (var i = 0; i < 30 && find.text(title).evaluate().isEmpty; i++) {
      await settle(tester, rounds: 5);
    }
    expect(find.text(title), findsOneWidget);
    await settle(tester);
  }

  List<String> names(WidgetTester tester) => [
    for (final row in tester.widgetList<DocumentRow>(find.byType(DocumentRow)))
      row.document.name,
  ];

  /// The first line of every page of the newest file.
  Future<List<String>> newest(WidgetTester tester) async {
    final titles = <String>[];
    await tester.runAsync(() async {
      final outputs = await library.documents.watchOutputs().first;
      final id = outputs.first.document.id;
      final pdf = await PdfEngine().open(
        await library.documents.open(id),
        askPassword: () async => null,
      );
      await pdf.pdf.loadPagesProgressively<void>();
      for (final page in pdf.pdf.pages) {
        final text = await page.loadText();
        titles.add(text!.fullText.trim().split('\n').first.trim());
      }
      await pdf.close();
    });
    return titles;
  }

  testWidgets('merge in a new order, open the result and come back', (
    tester,
  ) async {
    await start(
      tester,
      files: {'A.pdf': threePages, 'B.pdf': handbook, 'C.pdf': scan},
    );
    library.access.nextPicks = [
      for (final name in ['A', 'B', 'C']) 'content://files/$name.pdf',
    ];
    await tap(tester, find.text('Merge'), rounds: 24);
    expect(find.textContaining('3 files, 11 pages'), findsOneWidget);

    await tap(tester, find.byTooltip('Remove C.pdf'));
    // Drags the second file above the first.
    final handle = find.byType(DragHandle).last;
    final drag = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 10; i++) {
      await drag.moveBy(const Offset(0, -12));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await drag.up();
    await settle(tester);
    await tap(tester, find.text('Merge 2 files'));
    await finish(tester, 'Saved a new file');
    expect(names(tester), ['B (merged).pdf']);
    expect(await newest(tester), [
      'Chapter 1', 'Chapter 2', 'Chapter 3', 'Chapter 4', 'Chapter 5', //
      'Chapter 6', 'Page 1', 'Page 2', 'Page 3',
    ]);

    await tap(tester, find.text('Open'), rounds: 40);
    expect(find.byType(PdfViewer), findsOneWidget);
    await tap(tester, find.byType(BackButton).last, rounds: 20);
    await tap(tester, find.text('Share'));
    expect(library.access.shared, ['copy as B (merged).pdf']);
    await tap(tester, find.text('Save to phone'));
    expect(library.access.saved.keys, ['B (merged).pdf']);
    expect(find.text('Saved'), findsOneWidget);

    // The sources were only used here, so they are not in the lists.
    await tap(tester, find.byType(BackButton).last, rounds: 20);
    await tap(tester, find.text('Home').last);
    expect(names(tester), ['B (merged).pdf']);
  });

  testWidgets('one file is not enough to merge', (tester) async {
    await start(tester, files: {'A.pdf': threePages});
    library.access.nextPicks = ['content://files/A.pdf'];
    await tap(tester, find.text('Merge'), rounds: 24);
    expect(find.textContaining('Add at least two files'), findsOneWidget);
    final button = find.widgetWithText(FilledButton, 'Merge 1 files');
    expect(tester.widget<FilledButton>(button).enabled, isFalse);
  });

  testWidgets('files from the list can be chosen, in the order of tapping', (
    tester,
  ) async {
    await start(
      tester,
      files: {'A.pdf': threePages, 'B.pdf': handbook},
      opened: {'A.pdf', 'B.pdf'},
    );
    await tap(tester, find.text('Merge'), rounds: 20);
    await tap(tester, find.text('A.pdf').last);
    await tap(tester, find.text('B.pdf').last);
    await tap(tester, find.text('Add 2 files'), rounds: 24);
    await tap(tester, find.text('Merge 2 files'));
    await finish(tester, 'Saved a new file');
    expect((await newest(tester)).take(4), [
      'Page 1', 'Page 2', 'Page 3', 'Chapter 1', //
    ]);
  });

  testWidgets('extract by tapping and typing', (tester) async {
    await start(tester, files: {'Handbook.pdf': handbook});
    await openTool(tester, 'Extract', 'Handbook.pdf');
    await tap(tester, find.text('2'));
    await tap(tester, find.text('3'));
    await tester.drag(find.byType(CustomScrollView).last, const Offset(0, 900));
    await settle(tester);
    expect(find.text('2-3'), findsOneWidget);
    expect(find.text('Extract 2 pages'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '2-9');
    await settle(tester);
    expect(find.textContaining('from 1 to 6'), findsOneWidget);
    final button = find.widgetWithText(FilledButton, 'Extract');
    expect(tester.widget<FilledButton>(button).enabled, isFalse);

    await tester.enterText(find.byType(TextField), '1, 5-6');
    await settle(tester);
    await tap(tester, find.text('Extract 3 pages'));
    await finish(tester, 'Saved a new file');
    expect(names(tester), ['Handbook (extracted).pdf']);
    expect(await newest(tester), ['Chapter 1', 'Chapter 5', 'Chapter 6']);
  });

  testWidgets('remove pages, but never all of them', (tester) async {
    await start(tester, files: {'A.pdf': threePages});
    await openTool(tester, 'Remove pages', 'A.pdf');
    await tester.enterText(find.byType(TextField), '1-3');
    await settle(tester);
    expect(find.text('At least one page has to stay.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '2');
    await settle(tester);
    expect(find.textContaining('2 pages stay'), findsOneWidget);
    await tap(tester, find.text('Remove 1 page'));
    await finish(tester, 'Saved a new file');
    expect(await newest(tester), ['Page 1', 'Page 3']);
  });

  testWidgets('rotate shows and saves the turn', (tester) async {
    await start(tester, files: {'A.pdf': threePages});
    await openTool(tester, 'Rotate', 'A.pdf');
    await tap(tester, find.text('270°'));
    await tap(tester, find.text('Select all'));
    final turned = tester.widgetList<RotatedBox>(find.byType(RotatedBox));
    expect(turned.map((box) => box.quarterTurns), everyElement(3));
    await tap(tester, find.text('Rotate 3 pages'));
    await finish(tester, 'Saved a new file');
    expect(names(tester), ['A (rotated).pdf']);
  });

  testWidgets('split by ranges and by number of pages', (tester) async {
    await start(tester, files: {'Handbook.pdf': handbook});
    await openTool(tester, 'Split', 'Handbook.pdf');
    await tester.enterText(find.byType(TextField), '1-2, 4');
    await settle(tester);
    expect(find.text('File 1: pages 1-2'), findsOneWidget);
    expect(find.text('File 2: page 4'), findsOneWidget);
    expect(find.text('Not in any file: 3, 5-6'), findsOneWidget);
    await tap(tester, find.text('Every few pages'));
    await tester.enterText(find.byType(TextField), '6');
    await settle(tester);
    expect(find.text('Enter a number from 1 to 5.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '4');
    await settle(tester);
    await tap(tester, find.text('Make 2 files'));
    await finish(tester, 'Saved 2 new files');
    expect(names(tester), [
      'Handbook (pages 1-4).pdf',
      'Handbook (pages 5-6).pdf',
    ]);
  });

  testWidgets('compress shows both sizes, then says when it cannot', (
    tester,
  ) async {
    await start(tester, files: {'Photos.pdf': photos, 'Small.pdf': scan});
    await openTool(tester, 'Compress', 'Photos.pdf');
    await tap(tester, find.text('Smallest'));
    await tap(tester, find.widgetWithText(FilledButton, 'Compress'));
    await finish(tester, 'Saved a smaller copy');
    expect(find.text('Before'), findsOneWidget);
    expect(find.text('525 KB'), findsOneWidget);
    expect(names(tester), ['Photos (compressed).pdf']);
    await tap(tester, find.byType(BackButton).last, rounds: 20);

    // The app knows a file now, so the sheet comes first.
    library.access.nextPick = 'content://files/Small.pdf';
    await tap(tester, find.text('Compress'), rounds: 20);
    await tap(tester, find.text('Photos (compressed).pdf'), rounds: 24);
    await tap(tester, find.text('Smallest'));
    await tap(tester, find.widgetWithText(FilledButton, 'Compress'));
    await finish(tester, 'This file could not be made smaller');
    await tap(tester, find.text('OK'));
    // The settings are still there for another try.
    expect(find.text('Quality'), findsOneWidget);
    expect(library.namesIn(library.copies), hasLength(1));
  });

  testWidgets('pictures become a PDF, and a bad one is named', (tester) async {
    final folder = Directory.systemTemp.createTempSync('nizy');
    addTearDown(() => folder.deleteSync(recursive: true));
    String save(String name, List<int> bytes) =>
        (File('${folder.path}/$name')..writeAsBytesSync(bytes)).path;
    final picture = img.Image(width: 40, height: 30);
    await start(
      tester,
      pictures: [
        save('a.png', img.encodePng(picture)),
        save('b.png', [1, 2, 3]),
        save('c.jpg', img.encodeJpg(picture)),
      ],
    );
    await tap(tester, find.text('Images to PDF'), rounds: 24);
    await tap(tester, find.text('Make PDF from 3 pictures'));
    await finish(tester, 'That did not work');
    expect(find.textContaining('Picture 2 cannot be read'), findsOneWidget);
    await tap(tester, find.text('OK'));
    await tap(tester, find.byTooltip('Remove Picture 2'));
    await tap(tester, find.text('Page size'));
    await tap(tester, find.text('Letter'));
    await tap(tester, find.text('Make PDF from 2 pictures'));
    await finish(tester, 'Saved a new file');
    expect(names(tester), ['Pictures.pdf']);
    expect(find.textContaining('2 pages'), findsOneWidget);
    await tap(tester, find.byType(BackButton).last, rounds: 20);
    // The app's copies of the pictures are gone.
    expect(folder.listSync(), isEmpty);
  });

  testWidgets('a locked file asks for its password', (tester) async {
    await start(tester, files: {'Locked.pdf': lockedPdf});
    await openTool(tester, 'Extract', 'Locked.pdf');
    expect(find.text('This PDF is locked'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'wrong');
    await tap(tester, find.widgetWithText(FilledButton, 'Open'), rounds: 20);
    expect(find.textContaining('not right'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'siri');
    await tap(tester, find.widgetWithText(FilledButton, 'Open'), rounds: 20);
    expect(find.text('The new file will not have a password.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '2');
    await settle(tester);
    await tap(tester, find.text('Extract 1 page'));
    await finish(tester, 'Saved a new file');
    expect(await newest(tester), ['Secret 2']);
  });

  testWidgets('files that cannot be used are explained', (tester) async {
    await start(tester, files: {'Closed.pdf': restricted});
    library.addFile('content://files/Bad.pdf', content: 'bad');
    await openTool(tester, 'Merge', 'Closed.pdf');
    library.access.nextPicks = [
      'content://files/Closed.pdf',
      'content://files/Bad.pdf',
    ];
    await tap(tester, find.text('Choose PDFs'), rounds: 24);
    expect(find.textContaining('does not allow making new'), findsOneWidget);
    await settle(tester, rounds: 60);
    expect(find.textContaining('damaged or is not a PDF'), findsOneWidget);
    expect(find.text('Choose PDFs'), findsOneWidget);
    await tester.runAsync(() async {
      final rows = library.database.select(library.database.documents);
      expect(await rows.get(), isEmpty);
    });
  });

  testWidgets('a full phone is explained and nothing is saved', (tester) async {
    await start(tester, files: {'A.pdf': threePages});
    library.access.free = 1000;
    await openTool(tester, 'Extract', 'A.pdf');
    await tester.enterText(find.byType(TextField), '1');
    await settle(tester);
    await tap(tester, find.text('Extract 1 page'));
    await finish(tester, 'That did not work');
    expect(find.textContaining('not enough free storage'), findsOneWidget);
    expect(library.namesIn(library.copies), isEmpty);
  });

  testWidgets('Back asks before it stops the work', (tester) async {
    await start(tester, files: {'Photos.pdf': photos});
    await openTool(tester, 'Compress', 'Photos.pdf');
    await tester.tap(find.widgetWithText(FilledButton, 'Compress'));
    // Real work stands still between frames, so the job is still running.
    await tester.pump();
    expect(find.text('Working'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Stop now?'), findsOneWidget);
    await tester.tap(find.text('Stop').last);
    await finish(tester, 'Stopped. Nothing was saved.');
    expect(find.text('Quality'), findsOneWidget);
    expect(library.namesIn(library.copies), isEmpty);
    expect(library.namesIn(library.working), isEmpty);
  });

  testWidgets('files made by the tools can be found and deleted', (
    tester,
  ) async {
    await start(tester, files: {'A.pdf': threePages});
    expect(find.text('Files you made'), findsNothing);
    await openTool(tester, 'Extract', 'A.pdf');
    await tester.enterText(find.byType(TextField), '1');
    await settle(tester);
    await tap(tester, find.text('Extract 1 page'));
    await finish(tester, 'Saved a new file');
    await tap(tester, find.byType(BackButton).last, rounds: 20);
    expect(find.text('1 file'), findsOneWidget);
    await tap(tester, find.text('Files you made'), rounds: 20);
    expect(names(tester), ['A (extracted).pdf']);
    await tap(tester, find.byTooltip('More options for A (extracted).pdf'));
    await tap(tester, find.text('Delete file'));
    await tap(tester, find.text('Delete'));
    expect(find.text('Nothing here yet'), findsOneWidget);
    expect(library.namesIn(library.copies), isEmpty);
    expect(library.access.files, hasLength(1));
  });

  for (final (size, scale, dark) in [
    (const Size(320, 568), 2.0, false),
    (const Size(844, 390), 2.0, true),
    (const Size(390, 844), 1.0, true),
    (const Size(1024, 1366), 1.3, false),
  ]) {
    testWidgets('every screen fits and is accessible, $size, $scale', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final folder = Directory.systemTemp.createTempSync('nizy');
      addTearDown(() => folder.deleteSync(recursive: true));
      final picture = File('${folder.path}/a.png')
        ..writeAsBytesSync(img.encodePng(img.Image(width: 40, height: 30)));
      Future<void> check() async {
        await settle(tester);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }

      await start(
        tester,
        files: {'Locked file.pdf': lockedPdf, 'A.pdf': threePages},
        opened: {'A.pdf'},
        pictures: [picture.path],
        size: size,
        textScale: scale,
        dark: dark,
      );
      await check();
      for (final tool in ['Split', 'Extract', 'Rotate', 'Remove pages']) {
        await tap(tester, find.text(tool), rounds: 20);
        if (tool == 'Split') await check();
        await tap(tester, find.text('A.pdf').last, rounds: 24);
        await check();
        // On a small screen the field starts below the edge.
        await reveal(tester, find.byType(TextField));
        await tester.enterText(find.byType(TextField), '2');
        await check();
        await tap(tester, find.byType(BackButton).last, rounds: 20);
      }
      await tap(tester, find.text('Images to PDF'), rounds: 24);
      await check();
      await tap(tester, find.byType(BackButton).last, rounds: 20);

      await tap(tester, find.text('Compress'), rounds: 20);
      await tap(tester, find.text('A.pdf').last, rounds: 24);
      await check();
      await tap(tester, find.byType(BackButton).last, rounds: 20);

      await tap(tester, find.text('Merge'), rounds: 20);
      await tap(tester, find.text('A.pdf').last);
      await check();
      await tap(tester, find.text('Add 1 file'), rounds: 24);
      await tap(tester, find.text('Add PDF'), rounds: 20);
      await tap(tester, find.text('A.pdf').last);
      await tap(tester, find.text('Add 1 file'), rounds: 24);
      await check();
      await reveal(tester, find.text('Merge 2 files'));
      await tester.pump();
      await tester.tap(find.text('Merge 2 files'));
      await tester.pump();
      expect(find.text('Working'), findsOneWidget);
      await finish(tester, 'Saved a new file');
      await check();
      await tap(tester, find.byType(BackButton).last, rounds: 20);
      await tap(tester, find.text('Files you made'), rounds: 20);
      await check();
      semantics.dispose();
    });
  }
}
