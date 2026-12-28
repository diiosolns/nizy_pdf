import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizy_pdf/core/widgets/document_tiles.dart';
import 'package:nizy_pdf/features/home/home_view.dart';

import '../support/example_documents.dart';
import '../support/test_app.dart';

void main() {
  HomeView home({bool grid = false, List<String>? log}) => HomeView(
    now: exampleNow,
    recent: exampleRecent,
    continueReading: exampleContinue,
    showGrid: grid,
    onOpenPdf: () => log?.add('pick'),
    onOpen: (document) => log?.add('open ${document.name}'),
    onMore: (document) => log?.add('more ${document.name}'),
    onFind: (document) => log?.add('find ${document.name}'),
    onSearch: () {},
    onSort: () {},
    onToggleGrid: () {},
  );

  testWidgets('a row opens, its menu and Find file do their own work', (
    tester,
  ) async {
    setScreen(tester, const Size(390, 1200));
    final log = <String>[];
    await tester.pumpWidget(wrapView(home(log: log)));
    await tester.tap(find.text('Tenancy agreement.pdf'));
    await tester.tap(find.byTooltip('More options for Tenancy agreement.pdf'));
    await tester.tap(find.text('Site drawings.pdf')); // Missing.
    await tester.tap(find.text('Find file'));
    await tester.tap(find.text('Business plan 2027.pdf'));
    await tester.tap(find.text('Open PDF'));
    expect(log, [
      'open Tenancy agreement.pdf',
      'more Tenancy agreement.pdf',
      'more Site drawings.pdf',
      'find Site drawings.pdf',
      'open Business plan 2027.pdf',
      'pick',
    ]);
  });

  testWidgets('shows details, progress and favourite status', (tester) async {
    setScreen(tester, const Size(390, 1200));
    await tester.pumpWidget(wrapView(home()));
    expect(find.text('320 KB · 2 pages · Today'), findsOneWidget);
    expect(find.text('780 KB · 18 pages · 12 Dec 2025'), findsOneWidget);
    expect(find.text('Page 12 of 24'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Favourite')), findsOneWidget);
    expect(find.text('File moved or deleted'), findsOneWidget);
  });

  testWidgets('the grid shows progress as a bar', (tester) async {
    setScreen(tester, const Size(390, 1200));
    await tester.pumpWidget(
      wrapView(
        HomeView(
          now: exampleNow,
          recent: [exampleContinue, ...exampleRecent],
          showGrid: true,
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(DocumentGridTile),
        matching: find.byType(LinearProgressIndicator),
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(RegExp('Page 12 of 24')), findsOneWidget);
  });

  testWidgets('without documents it explains itself', (tester) async {
    await tester.pumpWidget(
      wrapView(HomeView(now: exampleNow, recent: const [])),
    );
    expect(find.text('Open your first PDF'), findsOneWidget);
    expect(find.byTooltip('Search'), findsNothing);
  });

  testWidgets('a wide screen puts the list beside Open PDF', (tester) async {
    setScreen(tester, const Size(1180, 820));
    await tester.pumpWidget(wrapView(home(grid: true)));
    expect(find.byType(DocumentGridTile), findsWidgets);
    expect(
      tester.getTopLeft(find.text('Recent')).dx,
      greaterThan(tester.getTopRight(find.text('Open PDF')).dx),
    );
  });

  for (final grid in [false, true]) {
    for (final size in const [Size(320, 568), Size(844, 390)]) {
      testWidgets('fits at 200% text, grid $grid, $size', (tester) async {
        setScreen(tester, size, textScale: 2);
        await tester.pumpWidget(wrapView(home(grid: grid)));
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
        await tester.pumpAndSettle();
      });
    }
  }

  for (final dark in [false, true]) {
    testWidgets('meets the accessibility guidelines, dark $dark', (
      tester,
    ) async {
      setScreen(tester, const Size(390, 1200));
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(wrapView(home(), dark: dark));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });
  }
}
