// Writes the store screenshots to store/. Not part of the test suite.
//
//   python3 tool/screenshots/example_files.py
//   flutter test tool/screenshots/store_test.dart
//   python3 tool/store_images.py
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizy_pdf/app/nizy_app.dart';
import 'package:nizy_pdf/l10n/app_localizations.dart';

import '../../test/support/test_app.dart';
import 'support.dart';

typedef _Device = ({
  String folder,
  Size pixels,
  double ratio,
  // Room for the clock and the home bar, which iOS draws itself.
  double top,
  double bottom,
  TargetPlatform platform,
});

const _Device _phone = (
  folder: 'phoneScreenshots',
  pixels: Size(1080, 1920),
  ratio: 2.625,
  top: 0,
  bottom: 0,
  platform: TargetPlatform.android,
);
const _Device _tablet = (
  folder: 'tenInchScreenshots',
  pixels: Size(1440, 2560),
  ratio: 1.8,
  top: 0,
  bottom: 0,
  platform: TargetPlatform.android,
);
const _Device _iphone = (
  folder: 'iphone-6.9',
  pixels: Size(1320, 2868),
  ratio: 3,
  top: 62,
  bottom: 34,
  platform: TargetPlatform.iOS,
);
const _Device _ipad = (
  folder: 'ipad-13',
  pixels: Size(2064, 2752),
  ratio: 2,
  top: 32,
  bottom: 20,
  platform: TargetPlatform.iOS,
);

void main() {
  setUpAll(loadFonts);

  for (final (store, language, device) in [
    ('google-play/en-US/images', 'en', _phone),
    ('google-play/sw/images', 'sw', _phone),
    ('google-play/en-US/images', 'en', _tablet),
    ('google-play/sw/images', 'sw', _tablet),
    ('app-store/en-US/screenshots', 'en', _iphone),
    ('app-store/en-US/screenshots', 'en', _ipad),
  ]) {
    testWidgets('$store ${device.folder}', (tester) async {
      debugDefaultTargetPlatformOverride = device.platform;
      setPixels(tester, device.pixels, device.ratio);
      final edges = FakeViewPadding(
        top: device.top * device.ratio,
        bottom: device.bottom * device.ratio,
      );
      tester.view.padding = edges;
      tester.view.viewPadding = edges;

      final l10n = lookupAppLocalizations(Locale(language));
      final library = (await tester.runAsync(exampleLibrary))!;
      Future<void> start(String theme) async {
        resetPreferences({'language': language, 'theme': theme});
        await tester.runAsync(
          () async => tester.pumpWidget(await buildApp(library: library)),
        );
        await settle(tester);
      }

      Future<void> tap(Finder finder) async {
        await reveal(tester, finder);
        await tester.pump();
        await tester.tap(finder);
        await settle(tester, rounds: 40);
      }

      Future<void> shot(String name) =>
          capture(tester, 'store/$store/${device.folder}/$name.png');

      const plan = 'Business plan 2027.pdf';
      await start('light');
      await shot('1_home');
      await tap(find.text(plan).hitTestable().first);
      await shot('2_reader');
      await tap(find.text(l10n.search));
      await tester.enterText(find.byType(TextField), 'shop');
      await settle(tester, rounds: 40);
      await shot('3_search');
      await tap(find.byTooltip(l10n.findClose));
      await tap(find.byType(BackButton));
      await tap(find.byIcon(Icons.build_outlined));
      await shot('4_tools');
      await tap(find.text(l10n.toolMerge));
      await tap(find.text(plan).last);
      await tap(find.text('Tenancy agreement.pdf').last);
      await tap(find.text(l10n.chooseAdd(2)));
      await shot('5_merge');
      await tap(find.byType(BackButton).last);
      await tap(find.text(l10n.toolRemove));
      await tap(find.text(plan).last);
      await tap(find.text('2'));
      await shot('6_remove_pages');
      await tester.pumpWidget(const SizedBox());
      await settle(tester);
      await start('dark');
      await shot('7_dark');
      expect(find.byType(NizyApp), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await settle(tester);
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
