import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizy_pdf/features/reader/reader_screen.dart';
import 'package:nizy_pdf/features/tools/tool_screen.dart';

import '../support/fake_ads.dart';
import '../support/library.dart';
import '../support/test_app.dart';

void main() {
  late FakeAds ads;
  late TestLibrary library;

  setUp(() {
    resetPreferences();
    ads = FakeAds();
    library = TestLibrary();
  });

  final banner = find.byKey(FakeAds.banner);

  Future<void> tab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await settle(tester);
  }

  /// Starts the app with one favourite in the list.
  Future<void> start(WidgetTester tester, {String? incoming}) async {
    setScreen(tester, const Size(390, 844));
    await tester.runAsync(() async {
      final uri = 'content://files/plan.pdf';
      library.addFile(uri);
      final id = await library.documents.resolve(uri);
      await library.documents.markOpened(
        id,
        pageCount: 3,
        locked: false,
        sizeBytes: 1000,
      );
      await library.documents.setFavourite(id, true);
    });
    await tester.pumpWidget(
      await buildApp(library: library, ads: ads, incoming: incoming),
    );
    await settle(tester);
  }

  testWidgets('Tools and Favourites have one ad, Home and Settings none', (
    tester,
  ) async {
    await start(tester);
    expect(find.text('plan.pdf'), findsWidgets);
    expect(banner, findsNothing);
    expect(ads.calls, isEmpty, reason: 'starting the app must not ask Google');

    for (final (label, count) in [
      ('Tools', 1),
      ('Favourites', 1),
      ('Settings', 0),
      ('Tools', 1),
      ('Home', 0),
    ]) {
      await tab(tester, label);
      expect(banner, findsNWidgets(count), reason: label);
      // Also none waiting out of sight.
      expect(ads.live, count, reason: label);
    }
  });

  testWidgets('Favourites without documents has no ad', (tester) async {
    await tester.pumpWidget(await buildApp(ads: ads));
    await settle(tester);
    await tab(tester, 'Favourites');
    expect(ads.calls, isEmpty);
  });

  testWidgets('no ad while reading, also when opened from Favourites', (
    tester,
  ) async {
    await start(tester);
    await tab(tester, 'Favourites');
    expect(ads.live, 1);
    ads.calls.clear();

    await tester.tap(find.text('plan.pdf').hitTestable());
    await tester.pump();
    await tester.pump();
    expect(ads.live, 0, reason: 'gone before the reader has slid in');
    await settle(tester);
    expect(find.byType(ReaderScreen), findsOneWidget);
    await tester.pump(const Duration(minutes: 5));
    expect(find.byKey(FakeAds.banner, skipOffstage: false), findsNothing);
    expect(ads.calls, isEmpty);

    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(banner, findsOneWidget);
  });

  testWidgets('a file from another app opens without any ad work', (
    tester,
  ) async {
    ads.needsConsent = true;
    library.addFile('content://chat/letter.pdf');
    await start(tester, incoming: 'content://chat/letter.pdf');
    expect(find.byType(ReaderScreen), findsOneWidget);
    await tester.pump(const Duration(minutes: 1));
    expect(ads.calls, isEmpty);
  });

  testWidgets('a tool and its file list have no ad', (tester) async {
    await start(tester);
    await tab(tester, 'Tools');
    ads.calls.clear();
    await tester.tap(find.text('Merge'));
    await settle(tester);
    expect(find.byType(ToolScreen), findsOneWidget);
    expect(ads.live, 0);
    expect(ads.calls, isEmpty);
  });

  testWidgets('an ad that arrives late moves nothing', (tester) async {
    ads.wait = const Duration(seconds: 3);
    await start(tester);
    await tab(tester, 'Tools');
    final before = tester.getRect(find.text('Merge'));
    expect(banner, findsNothing);
    await tester.pump(const Duration(seconds: 10));
    await settle(tester);
    expect(banner, findsOneWidget);
    expect(tester.getRect(find.text('Merge')), before);
  });

  testWidgets('the ad keeps its distance from buttons and cards', (
    tester,
  ) async {
    await start(tester);
    await tab(tester, 'Favourites');
    final ad = tester.getRect(banner);
    expect(
      ad.top - tester.getRect(find.byTooltip('Sort')).bottom,
      greaterThanOrEqualTo(16),
    );
    final card = find.ancestor(
      of: find.text('plan.pdf').hitTestable(),
      matching: find.byType(InkWell),
    );
    expect(
      tester.getRect(card.first).top - ad.bottom,
      greaterThanOrEqualTo(24),
    );
    // In place while the list scrolls.
    await tester.drag(
      find.text('plan.pdf').hitTestable(),
      const Offset(0, -80),
    );
    await tester.pump();
    expect(tester.getRect(banner), ad);
  });

  testWidgets('offline, the room closes and stays closed without a message', (
    tester,
  ) async {
    await start(tester);
    ads.offline = true;
    await tab(tester, 'Tools');
    expect(banner, findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    final closed = tester.getRect(find.text('Merge')).top;

    ads.calls.clear();
    await tab(tester, 'Home');
    await tab(tester, 'Tools');
    expect(tester.getRect(find.text('Merge')).top, closed);
    expect(ads.calls, isEmpty, reason: 'it waits before it tries again');
  });

  testWidgets('no ad in the background, and a new one on return', (
    tester,
  ) async {
    // A failure must not leave the other tests in the background.
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
    await start(tester);
    await tab(tester, 'Tools');
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
    expect(ads.live, 0);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
    expect(ads.live, 1);
    expect(banner, findsOneWidget);
  });

  testWidgets('consent is asked on Tools, not at the start', (tester) async {
    ads.needsConsent = true;
    await start(tester);
    expect(ads.calls, isEmpty);
    await tab(tester, 'Tools');
    expect(ads.calls, ['consent', 'load form', 'show form', 'start', 'ad']);
  });

  testWidgets('the consent form does not cover an open sheet', (tester) async {
    ads
      ..needsConsent = true
      ..wait = const Duration(seconds: 2);
    await start(tester);
    await tab(tester, 'Favourites');
    await tester.tap(find.byTooltip('Sort'));
    await settle(tester);
    await tester.pump(const Duration(seconds: 10));
    await settle(tester);
    expect(ads.calls, contains('load form'));
    expect(ads.calls, isNot(contains('show form')));
  });

  testWidgets('turning the phone removes the ad and brings it back', (
    tester,
  ) async {
    await start(tester);
    await tab(tester, 'Tools');
    tester.view.physicalSize = const Size(844, 390);
    await settle(tester);
    expect(banner, findsNothing);
    expect(ads.live, 0);
    tester.view.physicalSize = const Size(390, 844);
    await settle(tester);
    expect(banner, findsOneWidget);
    expect(ads.live, 1);
  });

  for (final (name, size, scale) in const [
    ('small phone, text 200%', Size(320, 568), 2.0),
    ('tablet', Size(1180, 820), 1.0),
  ]) {
    testWidgets('fits with an ad: $name', (tester) async {
      ads.size = Size(size.width.clamp(0, 720), 90);
      await start(tester);
      setScreen(tester, size, textScale: scale);
      final semantics = tester.ensureSemantics();
      for (final label in ['Tools', 'Favourites']) {
        await tab(tester, label);
        expect(banner, findsOneWidget);
        expect(find.bySemanticsLabel('Advertisement'), findsOneWidget);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      semantics.dispose();
    });
  }

  testWidgets('Settings offers the choices only where they are required', (
    tester,
  ) async {
    await start(tester);
    await tab(tester, 'Settings');
    expect(find.text('Ad privacy choices'), findsNothing);

    ads.offersChoices = true;
    await tester.pumpWidget(await buildApp(library: library, ads: ads));
    await settle(tester);
    await tab(tester, 'Settings');
    await reveal(tester, find.text('Ad privacy choices'));
    await tester.pump();
    await tester.tap(find.text('Ad privacy choices'));
    await settle(tester);
    expect(ads.calls.last, 'choices');
    expect(find.byType(SnackBar), findsNothing);

    ads.offline = true;
    await tester.tap(find.text('Ad privacy choices'));
    await settle(tester);
    expect(find.textContaining('could not be loaded'), findsOneWidget);
  });

  test('only Tools and Favourites have a place for ads', () {
    Set<String> users(String text) => {
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          if (file.readAsStringSync().contains(text)) file.path,
    };
    expect(users('/ad_slot.dart'), {
      'lib/features/favourites/favourites_screen.dart',
      'lib/features/tools/tools_screen.dart',
    });
    expect(users('/ad_service.dart'), {
      'lib/core/ads/ad_slot.dart',
      'lib/features/settings/settings_screen.dart',
    });
    expect(users('package:google_mobile_ads'), {
      'lib/data/ads/google_ad_platform.dart',
    });
  });
}
