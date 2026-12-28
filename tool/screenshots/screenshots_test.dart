// Writes design screenshots to docs/design/phase-8. Not part of the test suite.
//
//   python3 tool/screenshots/example_files.py
//   flutter test tool/screenshots/screenshots_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizy_pdf/data/pdf/pdf_engine.dart';
import 'package:nizy_pdf/l10n/app_localizations.dart';

import '../../test/support/fake_ads.dart';
import '../../test/support/library.dart';
import '../../test/support/test_app.dart';

const _phone = Size(390, 844);

Future<void> _loadFonts() async {
  // The fonts ship with the Flutter SDK that runs this test.
  final sdk = File(Platform.resolvedExecutable).path.split('/bin/cache/').first;
  final fonts = '$sdk/bin/cache/artifacts/material_fonts';
  Future<ByteData> read(String name) async =>
      ByteData.sublistView(await File('$fonts/$name').readAsBytes());
  final roboto = FontLoader('Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold']) {
    roboto.addFont(read('Roboto-$weight.ttf'));
  }
  await roboto.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(read('MaterialIcons-Regular.otf'));
  await icons.load();
}

Future<void> _capture(WidgetTester tester, String name) async {
  final view = tester.binding.renderViews.first;
  await tester.runAsync(() async {
    final layer = view.debugLayer! as OffsetLayer;
    final image = await layer.toImage(view.paintBounds);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('docs/design/phase-8/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(data!.buffer.asUint8List());
  });
}

void _screen(WidgetTester tester, Size size) {
  setScreen(tester, size);
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
}

/// Example files for the pictures. The names are made up.
Future<TestLibrary> _exampleLibrary() async {
  final library = TestLibrary();
  final examples = Directory('build/screenshot-files');
  for (final (name, page) in [
    ('Katiba ya kikundi.pdf', null),
    ('Mwongozo wa mtumiaji.pdf', null),
    ('Tenancy agreement.pdf', null),
    ('Business plan 2027.pdf', 4),
    ('School fees 2027.pdf', null),
    ('Safari photos.pdf', null),
  ]) {
    final uri = 'content://files/$name';
    final file = library.addFile(uri, canRename: true).file;
    File('${examples.path}/$name').copySync(file.path);
    final id = await library.documents.resolve(uri);
    library.now = library.now.add(const Duration(seconds: 1));
    final pdf = await PdfEngine().open(
      await library.documents.open(id),
      askPassword: () async => null,
    );
    await library.documents.markOpened(
      id,
      pageCount: pdf.pageCount,
      locked: false,
      sizeBytes: pdf.sizeBytes,
    );
    final thumbnail = await PdfEngine().thumbnail(pdf);
    await library.documents.saveThumbnail(id, thumbnail!);
    await pdf.close();
    if (page != null) await library.documents.savePage(id, page);
  }
  return library;
}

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
  setUpAll(_loadFonts);

  for (final (language, dark) in [('en', false), ('sw', false), ('sw', true)]) {
    final suffix = '$language-${dark ? 'dark' : 'light'}';

    testWidgets('app $suffix', (tester) async {
      _screen(tester, _phone);
      resetPreferences({
        'language': language,
        'theme': dark ? 'dark' : 'light',
      });
      final l10n = lookupAppLocalizations(Locale(language));
      Future<void> shot(String name) async {
        await settle(tester);
        // Pictures decode outside the test clock.
        for (final image in find.byType(Image).evaluate()) {
          await tester.runAsync(
            () => precacheImage((image.widget as Image).image, image),
          );
        }
        await settle(tester);
        await _capture(tester, '$name-$suffix');
      }

      await tester.runAsync(() async {
        final library = await _exampleLibrary();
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
      _screen(tester, const Size(390, 1180));
      await shot('settings');
      _screen(tester, _phone);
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
