import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app.dart';

void main() {
  setUp(resetPreferences);

  Finder tab(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  int selectedTab(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

  Brightness brightness(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(NavigationBar))).brightness;

  testWidgets('tabs are in the agreed order and each opens', (tester) async {
    await tester.pumpWidget(await buildApp());
    await tester.pumpAndSettle();
    const labels = ['Home', 'Favourites', 'Tools', 'Settings'];
    expect(
      tester
          .widgetList<NavigationDestination>(find.byType(NavigationDestination))
          .map((destination) => destination.label),
      labels,
    );
    for (final (index, label) in labels.indexed) {
      await tester.tap(tab(label));
      await tester.pumpAndSettle();
      expect(selectedTab(tester), index);
    }
  });

  testWidgets('Back returns to Home before leaving the app', (tester) async {
    await tester.pumpWidget(await buildApp());
    await tester.pumpAndSettle();
    await tester.tap(tab('Tools'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(selectedTab(tester), 0);
  });

  testWidgets('theme choice applies at once and survives a restart', (
    tester,
  ) async {
    await tester.pumpWidget(await buildApp());
    await tester.pumpAndSettle();
    expect(brightness(tester), Brightness.light);

    await tester.tap(tab('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Theme'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(brightness(tester), Brightness.dark);

    await tester.pumpWidget(await buildApp());
    await tester.pumpAndSettle();
    expect(brightness(tester), Brightness.dark);
  });

  testWidgets('system theme follows the device', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(await buildApp());
    await tester.pumpAndSettle();
    expect(brightness(tester), Brightness.dark);
  });

  testWidgets('an unknown stored theme falls back to system', (tester) async {
    resetPreferences({'theme': 'sepia'});
    await tester.pumpWidget(await buildApp());
    await tester.pumpAndSettle();
    expect(brightness(tester), Brightness.light);
  });

  testWidgets('licences open above the tabs', (tester) async {
    await tester.pumpWidget(await buildApp());
    await tester.pumpAndSettle();
    await tester.tap(tab('Settings'));
    await tester.pumpAndSettle();
    await reveal(tester, find.text('Open-source licences'));
    await tester.tap(find.text('Open-source licences'));
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
    expect(find.byType(NavigationBar).hitTestable(), findsNothing);
  });

  // A layout overflow fails these tests by itself.
  for (final (name, size, scale) in const [
    ('small phone', Size(320, 568), 1.0),
    ('small phone, text 200%', Size(320, 568), 2.0),
    ('phone landscape, text 200%', Size(844, 390), 2.0),
    ('tablet', Size(1180, 820), 1.0),
  ]) {
    testWidgets('all tabs fit: $name', (tester) async {
      setScreen(tester, size, textScale: scale);
      await tester.pumpWidget(await buildApp());
      await tester.pumpAndSettle();
      for (final label in ['Home', 'Favourites', 'Tools', 'Settings']) {
        await tester.tap(tab(label));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Theme'));
      await tester.pumpAndSettle();
    });
  }

  testWidgets('tabs meet the accessibility guidelines', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(await buildApp());
    await tester.pumpAndSettle();
    for (final label in ['Home', 'Favourites', 'Tools', 'Settings']) {
      await tester.tap(tab(label));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }
    semantics.dispose();
  });
}
