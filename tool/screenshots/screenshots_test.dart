// Writes design screenshots to docs/design/phase-8. Not part of the test suite.
//
//   python3 tool/screenshots/example_files.py
//   flutter test tool/screenshots/screenshots_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizy_pdf/l10n/app_localizations.dart';

import '../../test/support/fake_ads.dart';
import '../../test/support/test_app.dart';
import 'support.dart';

const _phone = Size(390, 844);

/// Marks where the banner goes. The real one is drawn by Google's SDK.
const _placeholder = ColoredBox(
  color: Color(0xFFFFFFFF),
  child: DecoratedBox(
    decoration: BoxDecoration(
      border: Border.fromBorderSide(BorderSide(color: Color(0xFF94A3B8))),
    ),
    child: Center(
      child: Text(
        'Test ad (placeholder)',
        style: TextStyle(color: Color(0xFF475569), fontSize: 14),
      ),
    ),
  ),
);

void main() {
  setUpAll(loadFonts);

  for (final (language, dark) in [('en', false), ('sw', false), ('sw', true)]) {
    final suffix = '$language-${dark ? 'dark' : 'light'}';

    testWidgets('app $suffix', (tester) async {
      setPixels(tester, _phone * 2, 2);
      resetPreferences({
        'language': language,
        'theme': dark ? 'dark' : 'light',
      });
      final l10n = lookupAppLocalizations(Locale(language));
      Future<void> shot(String name) =>
          capture(tester, 'docs/design/phase-8/$name-$suffix.png');

      await tester.runAsync(() async {
        final library = await exampleLibrary();
        final ids = await library.database
            .customSelect('SELECT id FROM documents ORDER BY id LIMIT 4')
            .get();
        for (final row in ids) {
          await library.documents.setFavourite(row.read<int>('id'), true);
        }
        await tester.pumpWidget(
          await buildApp(
            library: library,
            ads: FakeAds(size: const Size(390, 61), view: _placeholder)
              ..offersChoices = true,
          ),
        );
      });
      await settle(tester);
      Future<void> tap(Finder finder) async {
        await reveal(tester, finder);
        await tester.pump();
        await tester.tap(finder);
        await settle(tester, rounds: 30);
      }

      await shot('home');
      await tap(find.byIcon(Icons.star_outline_rounded).hitTestable());
      await shot('favourites');
      await tap(find.byIcon(Icons.build_outlined));
      await shot('tools');
      await tap(find.byIcon(Icons.tune_rounded));
      // Tall enough for the whole list.
      setPixels(tester, const Size(390, 1180) * 2, 2);
      await shot('settings');
      setPixels(tester, _phone * 2, 2);
      await settle(tester);
      await tap(find.text(l10n.privacyPolicy));
      await tester.drag(
        find.byType(Scrollable).hitTestable().last,
        const Offset(0, -760),
      );
      await shot('privacy');
      await tester.pumpWidget(const SizedBox());
      await settle(tester);
    });
  }
}
